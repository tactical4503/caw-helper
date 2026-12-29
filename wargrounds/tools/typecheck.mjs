// Strict Luau type check of src/ against Roblox's real API definitions.
// The definitions (published by the luau-lsp project) are downloaded once into tools/.cache.
import { Analysis } from '@luau-rs/luau/analysis';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, readdirSync } from 'node:fs';
import { dirname, join, posix, relative } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, '..');
const cache = join(here, '.cache', 'globalTypes.d.luau');
if (!existsSync(cache)) {
  mkdirSync(dirname(cache), { recursive: true });
  execFileSync('curl', ['-fsSL', '-o', cache, 'https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/main/scripts/globalTypes.d.luau']);
}

// The full definition file (2,400 classes) is too large for this checker in one piece. Keep every
// class the source mentions plus everything those inherit; types outside that set become `any`.
function prune(text, source) {
  text = text.replace(/^--#METADATA#.*$/m, '');
  const blocks = new Map();
  const outside = text.replace(/^declare extern type (\w+)(?: extends (\w+))? with(?: end$|[\s\S]*?^end$)/gm, (whole, name, base) => {
    blocks.set(name, { whole, base });
    return '';
  });
  const mentioned = new Set(source.match(/\b[A-Za-z]\w*\b/g));
  const keep = new Set();
  const add = (name) => {
    while (name && blocks.has(name) && !keep.has(name)) { keep.add(name); name = blocks.get(name).base; }
  };
  for (const n of ['Enum', 'EnumItem', 'Object', 'Instance', 'DataModel', 'LuaSourceContainer', 'RBXScriptConnection', 'RBXScriptSignal', 'Player', 'BasePart']) add(n);
  for (const name of blocks.keys()) {
    const e = name.match(/^Enum(\w+?)(_INTERNAL)?$/);
    if (e ? mentioned.has(e[1]) && source.includes('Enum.' + e[1]) : mentioned.has(name)) add(name);
  }
  const unknown = [...blocks.keys()].filter((n) => !keep.has(n));
  const aliases = [...outside.matchAll(/^(?:export )?type (\w+)/gm)].map((m) => m[1]);
  const carried = ['RBXScriptSignal', 'RaycastResult'];
  const drop = new Set([...unknown, ...aliases.filter((n) => !carried.includes(n) && !/^(Content|Protected|Binary)/.test(n))]);
  const carriedText = carried.map((n) => outside.match(new RegExp(`^export type ${n}[\\s\\S]*?^\\}`, 'm'))[0]);
  const soften = (chunk) => chunk.replace(/(?<=[:|<>({,?\s-]\s*)\b[A-Za-z]\w*\b(?!\s*[:(])/g, (w) => (drop.has(w) ? 'any' : w));
  const enums = [...keep].filter((n) => n.endsWith('_INTERNAL')).map((n) => `\t${n.slice(4, -9)}: ${n},`);
  const kept = [...blocks].filter(([n]) => keep.has(n)).map(([, b]) => {
    const [head, ...body] = b.whole.split('\n');
    return [head, ...body.map(soften)].join('\n');
  });
  const constructors = [...outside.matchAll(/^declare (\w+): \{[\s\S]*?^\}/gm)].filter((m) => blocks.has(m[1]) ? keep.has(m[1]) : ['task'].includes(m[1])).map((m) => soften(m[0]));
  return [
    'type ContentId = string\ntype ProtectedString = string\ntype BinaryString = string',
    ...kept, ...carriedText,
    `declare Enum: {\n${enums.join('\n')}\n}`,
    ...constructors,
    'declare function warn<T...>(...: T...)\ndeclare game: DataModel\ndeclare script: LuaSourceContainer',
  ].join('\n\n');
}

const files = readdirSync(join(root, 'src'), { recursive: true }).filter((f) => f.endsWith('.luau')).map((f) => 'src/' + f.replaceAll('\\', '/'));
const MOUNT = { 'src/shared/': '@game/ReplicatedStorage/WARGROUNDS/' };
const names = new Set(files.map((f) => f.replace(/\.luau$/, '')));
const analysis = await Analysis.create({ mode: 'strict', lint: true });
const defs = prune(readFileSync(cache, 'utf8'), files.map((f) => readFileSync(join(root, f), 'utf8')).join('\n'));
if (process.env.DUMP_DEFS) (await import('node:fs')).writeFileSync(process.env.DUMP_DEFS, defs);
analysis.addDefinition('@roblox', defs);

let missing = 0;
for (const file of files) {
  const name = file.replace(/\.luau$/, '');
  // luau-lsp resolves these calls to concrete classes with built-in magic; spell that out here.
  const concrete = (text) => text
    .replace(/game:GetService\("(\w+)"\)/g, '((game:GetService("$1") :: any) :: $1)')
    .replace(/(?<![\w.])Instance\.new\("(\w+)"\)/g, '((Instance.new("$1") :: any) :: $1)');
  // `x: Enum.Material` as a type is likewise luau-lsp shorthand for EnumMaterial.
  const enumTypes = (text) => text.replace(/\bEnum\.([A-Z]\w+)(?![\w.])/g, 'Enum$1');
  // Point @game/... requires at the source tree, exactly as default.project.json maps them.
  const source = enumTypes(concrete(readFileSync(join(root, file), 'utf8'))).replace(/require\("([^"]+)"\)/g, (_, path) => {
    let target = path;
    for (const [dir, mount] of Object.entries(MOUNT)) target = target.replace(mount, dir);
    if (target.startsWith('.')) target = posix.join(posix.dirname(name), target);
    if (!names.has(target)) { console.log(`${file}: unresolved require ${path}`); missing++; }
    let rel = posix.relative(posix.dirname(name), target);
    if (!rel.startsWith('.')) rel = './' + rel;
    return `require("${rel}")`;
  });
  analysis.setModule(name, source);
}
let errors = missing, warnings = 0;
for (const { name, result } of analysis.checkModules([...names])) {
  for (const d of result.diagnostics) {
    if (d.module !== name) continue;
    if (d.severity === 'error') errors++; else warnings++;
    console.log(`${d.module}.luau:${d.location.begin.line + 1}: ${d.severity}: ${d.message.split('\n').slice(0, 4).join(' ')}`);
  }
}
console.log(`${files.length} files, ${errors} errors, ${warnings} warnings`);
process.exit(errors ? 1 : 0);
