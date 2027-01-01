// The project's build, test, review and product policies as the landing branch has them now,
// each written to a file in the run's artifacts, for the build and check stages. The stage's
// agents read these files instead of the policy in their own checkout: that checkout is the
// change's branch, cut when the item was first built, so a policy changed since would
// otherwise reach the change only if it were built again from the start.
//
// Inputs: `onto`, the landing branch; `build_policy`, `test_policy`, `review_policy` and
// `product_policy`, the pack settings of those names (relative to the project, or absolute).
// Prints, as JSON, the path to read for each (empty when the setting names none) and `from`,
// the commit they were read at. A setting the landing branch does not have yet, such as a
// policy this change adds, is read from the checkout; an absolute path outside the project is
// read as it is. With no `origin`, the local landing branch is read.
import { execFileSync } from 'node:child_process';
import { mkdirSync, writeFileSync } from 'node:fs';
import { isAbsolute, join } from 'node:path';
import { artifactsDir, emit, input } from 'archon:script';
import { fetchedBranch } from '../fetched.ts';

const git = (...args: string[]) =>
  execFileSync('git', args, { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] });

const onto = input('onto').trim() || (process.env.BASE_BRANCH ?? '').trim();
if (!onto) throw new Error('policies: no landing branch was given');
const root = git('rev-parse', '--show-toplevel').trim();
let from = '';
try { from = fetchedBranch(onto); } catch { from = `refs/heads/${onto}`; }
const dir = join(artifactsDir(), 'policies');
mkdirSync(dir, { recursive: true });

const read = (name: string, setting: string): string => {
  if (!setting) return '';
  if (isAbsolute(setting) && !setting.startsWith(`${root}/`)) return setting;
  const path = setting.startsWith(`${root}/`) ? setting.slice(root.length + 1) : setting;
  let text: string;
  try { text = git('show', `${from}:${path}`); } catch { return join(root, path); }
  const file = join(dir, `${name}.md`);
  writeFileSync(file, text);
  return file;
};

emit({
  build: read('build', input('build_policy').trim()),
  test: read('test', input('test_policy').trim()),
  review: read('review', input('review_policy').trim()),
  product: read('product', input('product_policy').trim()),
  from,
});
