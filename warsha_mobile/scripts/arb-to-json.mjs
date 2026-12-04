#!/usr/bin/env node
/**
 * Convert the Flutter ARB files (warsha_app/l10n/app_{ar,en}.arb) into i18next
 * JSON (src/i18n/locales/{ar,en}.json). Re-run with `npm run i18n:sync` after
 * editing the ARB files, until the Flutter app is retired and the JSON becomes
 * the source of truth.
 *
 * - `{name}` placeholders become i18next `{{name}}`.
 * - ICU plurals `{count, plural, one{..} other{..}}` become `key_one` / `key_other`
 *   (any CLDR category, plus `=0` -> `_zero`), which i18next resolves with
 *   Intl.PluralRules, so Arabic categories work too.
 * - `@key` metadata entries and `@@locale` are dropped.
 */
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const arbDir = join(here, '../../warsha_app/l10n');
const outDir = join(here, '../src/i18n/locales');

const placeholders = (s) => s.replace(/\{(\w+)\}/g, '{{$1}}');

/** Parse `{var, plural, cat{text} cat{text}}`; returns null if not a plural. */
function parsePlural(value) {
  const m = value.match(/^\{\s*(\w+)\s*,\s*plural\s*,(.*)\}$/s);
  if (!m) return null;
  const body = m[2];
  const forms = {};
  let i = 0;
  while (i < body.length) {
    const sel = body.slice(i).match(/^\s*(=?\w+)\s*\{/);
    if (!sel) break;
    i += sel[0].length;
    let depth = 1;
    let j = i;
    while (j < body.length && depth > 0) {
      if (body[j] === '{') depth++;
      else if (body[j] === '}') depth--;
      j++;
    }
    forms[sel[1]] = body.slice(i, j - 1);
    i = j;
  }
  return { variable: m[1], forms };
}

const CATEGORY = { '=0': 'zero', '=1': 'one', '=2': 'two' };

function convert(locale) {
  const arb = JSON.parse(readFileSync(join(arbDir, `app_${locale}.arb`), 'utf8'));
  const out = {};
  for (const [key, value] of Object.entries(arb)) {
    if (key.startsWith('@')) continue;
    const plural = parsePlural(value);
    if (plural) {
      for (const [cat, text] of Object.entries(plural.forms)) {
        const suffix = CATEGORY[cat] ?? cat;
        out[`${key}_${suffix}`] = placeholders(text);
      }
    } else {
      out[key] = placeholders(value);
    }
  }
  mkdirSync(outDir, { recursive: true });
  writeFileSync(join(outDir, `${locale}.json`), JSON.stringify(out, null, 2) + '\n');
  return Object.keys(out).length;
}

for (const locale of ['ar', 'en']) {
  console.log(`${locale}: ${convert(locale)} keys`);
}
