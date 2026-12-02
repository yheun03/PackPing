import { spawnSync } from 'node:child_process';
import { randomUUID } from 'node:crypto';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../', import.meta.url));
const repo = 'yheun03/packping';
const workflow = 'pages.yml';
const checkOnly = process.argv.slice(2).includes('--check');

function run(command, args, inherit = false) {
  const result = spawnSync(command, args, {
    cwd: root,
    encoding: 'utf8',
    stdio: inherit ? 'inherit' : 'pipe',
  });
  if (result.error?.code === 'ENOENT') {
    throw new Error(command === 'gh'
      ? 'GitHub CLI가 필요합니다. macOS에서는 brew install gh 후 gh auth login을 실행하세요.'
      : `${command} 명령을 찾을 수 없습니다.`);
  }
  if (result.error || result.status !== 0) {
    throw new Error(`${command} ${args.slice(0, 2).join(' ')} 실패. ${result.stderr?.trim() || '위 출력 또는 GitHub Actions 실행 기록을 확인하세요.'}`);
  }
  return result.stdout?.trim() || '';
}

try {
  if (process.argv.slice(2).some((arg) => arg !== '--check')) {
    throw new Error('지원하는 옵션은 --check입니다. npm run deploy -- --check는 배포 없이 사전 검사만 합니다.');
  }
  run('gh', ['--version']);
  run('gh', ['auth', 'status', '--hostname', 'github.com']);
  const origin = run('git', ['remote', 'get-url', 'origin']);
  if (!/^https:\/\/github\.com\/yheun03\/packping(?:\.git)?\/?$|^git@github\.com:yheun03\/packping(?:\.git)?$/.test(origin)) {
    throw new Error('origin이 yheun03/packping 저장소인지 확인하세요.');
  }
  if (run('git', ['branch', '--show-current']) !== 'main') {
    throw new Error('배포는 main 브랜치에서 실행하세요.');
  }
  if (run('git', ['status', '--porcelain'])) {
    throw new Error('커밋하지 않은 변경이 있습니다. 변경을 커밋하고 main에 push한 뒤 다시 실행하세요.');
  }
  const revision = run('git', ['rev-parse', 'HEAD']);
  const remoteRevision = run('git', ['ls-remote', 'origin', 'refs/heads/main']).split(/\s+/)[0];
  if (revision !== remoteRevision) {
    throw new Error('로컬 HEAD와 GitHub main이 다릅니다. main을 동기화하고 push한 뒤 다시 실행하세요.');
  }
  let pages;
  try {
    pages = JSON.parse(run('gh', ['api', `repos/${repo}/pages`]));
  } catch (error) {
    if (!error.message.includes('HTTP 404')) throw error;
    // A private or inaccessible repository can also return 404. Check access first.
    run('gh', ['api', `repos/${repo}`, '--jq', '.full_name']);
    throw new Error(`저장소에 접근할 수 있지만 GitHub Pages가 아직 활성화되지 않았습니다.\nhttps://github.com/${repo}/settings/pages\nBuild and deployment > Source를 GitHub Actions로 선택한 뒤 npm run deploy를 다시 실행하세요.`);
  }
  if (pages.build_type !== 'workflow') {
    throw new Error('GitHub 저장소 Settings > Pages > Source를 GitHub Actions로 설정하세요.');
  }
  if (checkOnly) {
    console.log('배포 사전 검사 통과. 외부 배포는 요청하지 않았습니다.');
    process.exit(0);
  }

  const deploymentId = randomUUID();
  run('gh', ['workflow', 'run', workflow, '--repo', repo, '--ref', 'main',
    '-f', `deployment_id=${deploymentId}`, '-f', `revision=${revision}`]);
  const actionsURL = `https://github.com/${repo}/actions/workflows/${workflow}`;
  console.log(`소개 홈페이지와 Flutter 웹 앱의 빌드 및 배포를 요청했습니다.\n${actionsURL}`);

  // Match this request rather than another user's deployment of the same commit.
  let deployment;
  for (let attempt = 0; attempt < 30; attempt++) {
    const runs = JSON.parse(run('gh', ['run', 'list', '--repo', repo, '--workflow', workflow,
      '--branch', 'main', '--event', 'workflow_dispatch', '--limit', '30',
      '--json', 'databaseId,displayTitle,url']));
    deployment = runs.find((item) => item.displayTitle === `PackPing Pages ${deploymentId}`);
    if (deployment) break;
    await new Promise((resolve) => setTimeout(resolve, 2000));
  }
  if (!deployment) {
    throw new Error(`배포 요청은 전송됐지만 실행 번호를 찾지 못했습니다. 재요청 전에 실행 기록을 확인하세요: ${actionsURL}`);
  }
  console.log(deployment.url);
  run('gh', ['run', 'watch', String(deployment.databaseId), '--repo', repo, '--exit-status'], true);
  console.log('배포 완료\n홈페이지: https://yheun03.github.io/packping/\n웹 앱: https://yheun03.github.io/packping/app/');
} catch (error) {
  console.error(error.message);
  process.exitCode = 1;
}
