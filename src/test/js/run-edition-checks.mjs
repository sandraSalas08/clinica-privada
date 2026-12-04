import {readFile, writeFile, mkdir} from 'node:fs/promises';

/** Uses only Node built-ins; fixture modules are copies of the real production source. */
export async function runEditionChecks(projectRoot) {
    const root = new URL(projectRoot.endsWith('/') ? projectRoot : projectRoot + '/');
    const directory = new URL('target/edition-js-checks/', root);
    await mkdir(directory, {recursive: true});
    const source = await readFile(new URL('src/main/webapp/js/medicamento-edicion.js', root), 'utf8');
    const tests = await readFile(new URL('src/test/js/medicamento-edicion.checks.js', root), 'utf8');
    const nonce = Date.now();
    const moduleName = 'medicamento-' + nonce;
    for (let i = 1; i <= 4; i++) await writeFile(new URL(moduleName + '.' + i + '.mjs', directory), source);
    const checksUrl = new URL('checks-' + nonce + '.mjs', directory);
    await writeFile(checksUrl, tests);
    const keys = ['document', 'window', 'location', 'bootstrap', 'fetch', 'Element', 'FormData', 'setTimeout', 'clearTimeout', 'mostrarCamposLote'];
    const originals = new Map(keys.map(key => [key, Object.getOwnPropertyDescriptor(globalThis, key)]));
    try {
        const checks = await import(checksUrl.href);
        return await checks.runMedicineEditChecks(new URL(moduleName + '.mjs', directory).href);
    } finally {
        for (const [key, descriptor] of originals) {
            if (descriptor) Object.defineProperty(globalThis, key, descriptor);
            else delete globalThis[key];
        }
    }
}
