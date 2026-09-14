const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const test = require('node:test');

const search = vm.createContext({});
vm.runInContext(fs.readFileSync(path.join(__dirname, '../quickshell/overlay/LauncherSearch.js'), 'utf8'), search);
const plain = value => JSON.parse(JSON.stringify(value));
const entries = search.prepareEntries([
    {id: 'firefox', name: 'Firefox', genericName: 'Navegador web', keywords: ['Internet']},
    {id: 'files', name: 'Arquivos', comment: 'Gerenciador de arquivos'},
    {id: 'settings', name: 'Configurações', keywords: ['Preferências']},
    {id: 'foot', name: 'Foot', genericName: 'Terminal'},
    {id: 'editor', name: 'Editor de texto'},
    {id: 'hidden', name: 'Hidden', noDisplay: true},
    {id: 'firefox', name: 'Duplicate'},
    null
]);
const ids = (query = '', favorites = [], recents = [], only = false) => plain(search.search(entries, query, favorites, recents, only)).map(app => app.id);

test('catalog excludes NoDisplay, null and duplicate entries', () => {
    assert.equal(entries.length, 5);
    assert.equal(entries[0].name, 'Firefox');
    assert.equal(search.prepareEntries([{id: 'unnamed'}])[0].name, 'unnamed');
});

test('search handles accents, case, whitespace and metadata', () => {
    assert.deepEqual(ids('  CONFIGURACOES '), ['settings']);
    assert.deepEqual(ids('preferencias'), ['settings']);
    assert.deepEqual(ids('gerenciador'), ['files']);
    assert.deepEqual(ids('firefox   internet'), ['firefox']);
    assert.deepEqual(ids('firefox nonexistent'), []);
});

test('abbreviations match names and exact matches outrank favorites', () => {
    assert.deepEqual(ids('ffx'), ['firefox']);
    assert.equal(ids('foot', ['firefox'])[0], 'foot');
    const catalog = search.prepareEntries([
        {id: 'extended', name: 'Code Editor'}, {id: 'exact', name: 'Code'},
        {id: 'fuzzy', name: 'Commodore'}
    ]);
    assert.deepEqual(plain(search.search(catalog, 'code', ['fuzzy'], ['extended'], false)).map(app => app.id), ['exact', 'extended', 'fuzzy']);
});

test('empty search prioritizes favorites, then recents, then names', () => {
    assert.deepEqual(ids('', ['foot'], ['firefox', 'files']), ['foot', 'firefox', 'files', 'settings', 'editor']);
    assert.deepEqual(ids('', ['foot', 'settings'], [], true), ['settings', 'foot']);
    assert.deepEqual(ids('firefox', ['foot'], [], true), []);
    assert.deepEqual(plain(search.search([], '', [], [], false)), []);
});

test('saved IDs recover from malformed settings and keep unique strings', () => {
    for (const value of ['invalid', '{}', 'null', '42'])
        assert.deepEqual(plain(search.readIds(value)), []);
    assert.deepEqual(plain(search.readIds('["foot",null,7,"foot","","firefox"]')), ['foot', 'firefox']);
    assert.deepEqual(plain(search.toggleFavorite(['foot'], 'foot')), []);
    assert.deepEqual(plain(search.toggleFavorite(['foot'], 'files')), ['foot', 'files']);
});

test('recents are unique, newest first and bounded to 20 entries', () => {
    const recent = Array.from({length: 25}, (_, i) => String(i));
    const result = plain(search.recordRecent(recent, '3'));
    assert.equal(result.length, 20);
    assert.equal(result[0], '3');
    assert.equal(result.filter(id => id === '3').length, 1);
});

test('launch preserves parsed arguments and working directory without shell interpolation', () => {
    const command = ['/opt/My App/bin/editor', 'a b', '$(literal)', ';literal'];
    const entry = {command, workingDirectory: '/tmp/My Files', runInTerminal: false};
    assert.deepEqual(plain(search.launchContext(entry, ['foot', '-e'])), {command, workingDirectory: '/tmp/My Files'});
    entry.runInTerminal = true;
    assert.deepEqual(plain(search.launchContext(entry, ['foot', '-e'])).command, ['foot', '-e', ...command]);
    assert.deepEqual(entry.command, command);
    assert.equal(search.launchContext(null, ['foot']), null);
    assert.equal(search.launchContext({command: []}, ['foot']), null);
    assert.equal(search.launchContext(entry, []), null);
});

test('absolute icon paths encode spaces, Unicode and URL delimiters', () => {
    assert.equal(search.fileUrl('/tmp/ícone #1?.png'), 'file:///tmp/%C3%ADcone%20%231%3F.png');
});
