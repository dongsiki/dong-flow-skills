import { createHash } from 'node:crypto';
import { readFileSync, realpathSync, statSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

export const REQUIRED = Object.freeze({
  web: ['visual-review', 'main-flow', 'responsive', 'keyboard', 'content-states'],
  figma: ['visual-review', 'native-editability', 'token-bindings', 'component-reuse', 'content-states'],
});
const sha256 = bytes => createHash('sha256').update(bytes).digest('hex');
const nonempty = value => typeof value === 'string' && value.trim().length > 0;
const isHash = value => typeof value === 'string' && /^[a-f0-9]{64}$/i.test(value);

function localFile(root, relative) {
  if (!nonempty(relative) || path.isAbsolute(relative)) throw new Error('Use a relative file path');
  const candidate = realpathSync(path.resolve(root, relative));
  const remainder = path.relative(root, candidate);
  if (remainder === '..' || remainder.startsWith(`..${path.sep}`) || path.isAbsolute(remainder)) {
    throw new Error('File resolves outside the project root');
  }
  if (!statSync(candidate).isFile()) throw new Error('Path must point to a file');
  return candidate;
}

export function inspectSources(manifest, rootPath) {
  const errors = [];
  const root = realpathSync(rootPath);
  if (manifest?.schemaVersion !== 1) errors.push('schemaVersion must be 1');
  const kind = manifest?.target?.kind;
  if (!Object.hasOwn(REQUIRED, kind ?? '')) errors.push('target.kind must be web or figma');
  if (!nonempty(manifest?.target?.location)) errors.push('target.location is required');
  const extra = manifest?.additionalRequiredChecks ?? [];
  if (!Array.isArray(extra) || extra.some(id => !nonempty(id))) errors.push('additionalRequiredChecks must contain nonempty IDs');
  const required = [...(REQUIRED[kind] ?? []), ...(Array.isArray(extra) ? extra.filter(nonempty) : [])];
  if (new Set(required).size !== required.length) errors.push('Required check IDs must be unique');
  const requestedSources = manifest?.sources;
  if (!Array.isArray(requestedSources) || requestedSources.length === 0) errors.push('At least one source file is required');
  const sources = [];
  const seen = new Set();
  for (const name of Array.isArray(requestedSources) ? requestedSources : []) {
    try {
      const absolute = localFile(root, name);
      const canonical = process.platform === 'win32' ? absolute.toLowerCase() : absolute;
      if (seen.has(canonical)) throw new Error('Duplicate source file');
      seen.add(canonical);
      sources.push({ path: name.replaceAll('\\', '/'), sha256: sha256(readFileSync(absolute)) });
    } catch (error) { errors.push(`Source ${String(name)}: ${error.message}`); }
  }
  sources.sort((a, b) => a.path < b.path ? -1 : a.path > b.path ? 1 : 0);
  const inputFingerprint = errors.length ? null : sha256(JSON.stringify({
    schemaVersion: 1, target: manifest.target, required: [...required].sort(), sources,
  }));
  return { root, required, sources, inputFingerprint, errors };
}

export function verifyManifest(manifest, rootPath) {
  let inspected;
  try { inspected = inspectSources(manifest, rootPath); }
  catch (error) { return { pass: false, errors: [error.message], checks: [] }; }
  const { root, required, sources, inputFingerprint } = inspected;
  const errors = [...inspected.errors];
  if (!Array.isArray(manifest?.checks)) errors.push('checks must be an array');
  const checks = Array.isArray(manifest?.checks) ? manifest.checks : [];
  const seen = new Set();
  const results = [];
  for (const check of checks) {
    const id = check?.id;
    const issues = [];
    if (!nonempty(id)) issues.push('Check ID is required');
    if (seen.has(id)) issues.push('Duplicate check ID');
    seen.add(id);
    if (!nonempty(check?.reason)) issues.push('An observed result or applicability reason is required');
    if (!inputFingerprint || check?.inputFingerprint !== inputFingerprint) issues.push('Check is stale or has no current input fingerprint');
    if (check?.status === 'not-applicable') {
      if (id === 'visual-review' || (manifest?.target?.kind === 'figma' && id === 'native-editability')) {
        issues.push('This check cannot be marked not-applicable');
      }
    } else if (check?.status === 'pass') {
      if (!Array.isArray(check.evidence) || check.evidence.length === 0) issues.push('Passing checks need evidence files');
      let hasScreenshot = false;
      for (const evidence of Array.isArray(check.evidence) ? check.evidence : []) {
        try {
          const absolute = localFile(root, evidence?.path);
          if (!isHash(evidence?.sha256) || sha256(readFileSync(absolute)) !== evidence.sha256.toLowerCase()) {
            throw new Error('Evidence hash is missing or changed');
          }
          if (/\.(png|jpe?g|webp)$/i.test(absolute)) hasScreenshot = true;
        } catch (error) { issues.push(`Evidence ${String(evidence?.path)}: ${error.message}`); }
      }
      if (id === 'visual-review' && !hasScreenshot) issues.push('Visual review needs a PNG, JPEG, or WebP screenshot');
    } else {
      issues.push(`Check is not passed: ${String(check?.status)}`);
    }
    results.push({ id: id ?? null, status: check?.status ?? null, valid: issues.length === 0, issues });
    errors.push(...issues.map(issue => `${id ?? '(missing ID)'}: ${issue}`));
  }
  for (const id of required) if (!seen.has(id)) errors.push(`Missing required check: ${id}`);
  return { pass: errors.length === 0, target: manifest?.target, inputFingerprint, sources, checks: results, errors };
}

function main() {
  const args = process.argv.slice(2);
  const manifestPath = args.shift();
  let rootPath = process.cwd();
  let fingerprintOnly = false;
  while (args.length) {
    const option = args.shift();
    if (option === '--root' && args.length) rootPath = args.shift();
    else if (option === '--fingerprint') fingerprintOnly = true;
    else throw new Error(`Unknown or incomplete option: ${option}`);
  }
  if (!manifestPath) throw new Error('Usage: node verify-design-evidence.mjs <manifest.json> [--root <project>] [--fingerprint]');
  const manifest = JSON.parse(readFileSync(manifestPath, 'utf8').replace(/^\uFEFF/, ''));
  if (fingerprintOnly) {
    const { root, ...result } = inspectSources(manifest, rootPath);
    console.log(JSON.stringify({ mode: 'fingerprint-only', ...result }, null, 2));
    process.exitCode = result.errors.length ? 1 : 0;
  } else {
    const result = verifyManifest(manifest, rootPath);
    console.log(JSON.stringify(result, null, 2));
    process.exitCode = result.pass ? 0 : 1;
  }
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try { main(); }
  catch (error) { console.log(JSON.stringify({ pass: false, errors: [error.message] }, null, 2)); process.exitCode = 1; }
}
