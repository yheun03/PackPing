import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import test from 'node:test';

const script = fileURLToPath(new URL('./deploy.mjs', import.meta.url));

// Substitute Git and GitHub CLI so no test can dispatch a real deployment.
function execute(scenario, args = []) {
  const folder = fs.mkdtempSync(path.join(os.tmpdir(), 'packping-deploy-'));
  const log = path.join(folder, 'calls.jsonl');
  const mock = `#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';
const args = process.argv.slice(2);
const tool = path.basename(process.argv[1]);
const scenario = process.env.DEPLOY_TEST_SCENARIO;
fs.appendFileSync(process.env.DEPLOY_TEST_LOG, JSON.stringify({tool, args}) + '\\n');
if (tool === 'git') {
  if (args[0] === 'remote') console.log(scenario === 'wrong-repo' ? 'https://github.com/example/other.git' : 'git@github.com:yheun03/packping.git');
  if (args[0] === 'branch') console.log(scenario === 'wrong-branch' ? 'feature' : 'main');
  if (args[0] === 'status' && scenario === 'dirty') console.log(' M website/pages/index.vue');
  if (args[0] === 'rev-parse') console.log('abc123');
  if (args[0] === 'ls-remote') console.log((scenario === 'not-pushed' ? 'def456' : 'abc123') + '\\trefs/heads/main');
} else {
  if (args[0] === 'auth' && scenario === 'no-auth') process.exit(1);
  if (args[0] === 'api' && (scenario === 'no-pages' || scenario === 'no-repo-access')) {
    if (args[1].endsWith('/pages') || scenario === 'no-repo-access') {
      console.error('gh: Not Found (HTTP 404)');
      process.exit(1);
    }
  }
  if (args[0] === 'api') console.log(JSON.stringify({build_type: scenario === 'wrong-pages' ? 'legacy' : 'workflow'}));
  if (args[0] === 'workflow') {
    const input = args.find((arg) => arg.startsWith('deployment_id='));
    fs.writeFileSync(process.env.DEPLOY_TEST_LOG + '.id', input.split('=')[1]);
  }
  if (args[0] === 'run' && args[1] === 'list') {
    const id = fs.readFileSync(process.env.DEPLOY_TEST_LOG + '.id', 'utf8');
    console.log(JSON.stringify([
      {databaseId: 99, displayTitle: 'PackPing Pages another-request', url: 'https://example.invalid/99'},
      {databaseId: 42, displayTitle: 'PackPing Pages ' + id, url: 'https://example.invalid/42'}
    ]));
  }
  if (args[0] === 'run' && args[1] === 'watch' && scenario === 'failed-build') process.exit(1);
}
`;
  try {
    fs.writeFileSync(path.join(folder, 'package.json'), '{"type":"module"}');
    for (const tool of ['git', 'gh']) {
      fs.writeFileSync(path.join(folder, tool), mock, { mode: 0o755 });
    }
    const result = spawnSync(process.execPath, [script, ...args], {
      encoding: 'utf8',
      env: { ...process.env, PATH: `${folder}${path.delimiter}${process.env.PATH}`,
        DEPLOY_TEST_SCENARIO: scenario, DEPLOY_TEST_LOG: log },
    });
    const calls = fs.readFileSync(log, 'utf8').trim().split('\n').map(JSON.parse);
    return { ...result, calls };
  } finally {
    fs.rmSync(folder, { recursive: true, force: true });
  }
}

for (const [scenario, message] of [
  ['wrong-repo', 'origin이'], ['wrong-branch', 'main 브랜치'],
  ['dirty', '커밋하지 않은'], ['not-pushed', 'GitHub main이 다릅니다'],
  ['no-auth', 'gh auth status 실패'], ['wrong-pages', 'Source를 GitHub Actions'],
  ['no-pages', 'Pages가 아직 활성화되지 않았습니다'],
  ['no-repo-access', 'HTTP 404'],
]) {
  test(`${scenario}: stop before deployment`, () => {
    const result = execute(scenario);
    assert.equal(result.status, 1);
    assert.ok(result.stderr.includes(message), result.stderr);
    if (scenario === 'no-repo-access') {
      assert.ok(!result.stderr.includes('Pages가 아직 활성화되지 않았습니다'));
    }
    assert.ok(!result.calls.some(({ args }) => args[0] === 'workflow'));
  });
}

test('--check performs no write and reports readiness', () => {
  const result = execute('ready', ['--check']);
  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stdout, /사전 검사 통과/);
  assert.ok(!result.calls.some(({ args }) => args[0] === 'workflow'));
});

test('dispatch pins the revision and watches only the matching request', () => {
  const result = execute('ready');
  assert.equal(result.status, 0, result.stderr);
  const dispatch = result.calls.find(({ args }) => args[0] === 'workflow');
  assert.ok(dispatch.args.includes('revision=abc123'));
  assert.ok(dispatch.args.includes('yheun03/packping'));
  const watch = result.calls.find(({ args }) => args[1] === 'watch');
  assert.equal(watch.args[2], '42');
  assert.ok(watch.args.includes('--exit-status'));
  assert.match(result.stdout, /배포 완료/);
  assert.ok(result.stdout.includes('https://yheun03.github.io/packping/app/'));
});

test('failed remote build returns failure without reporting deployment success', () => {
  const result = execute('failed-build');
  assert.equal(result.status, 1);
  assert.doesNotMatch(result.stdout, /배포 완료/);
});
