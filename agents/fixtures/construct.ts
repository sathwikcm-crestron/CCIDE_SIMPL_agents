import { test as base, _electron as electron, ElectronApplication, Page } from '@playwright/test';
import { execFileSync, spawn } from 'child_process';
import { existsSync } from 'fs';
import { homedir } from 'os';
import { dirname, join } from 'path';

// Crestron Construct is an Electron app; Playwright must launch it in Electron mode
// (connecting to an already running app via CDP fails: "Browser context management is not supported").
const WINDOWS = process.platform === 'win32';
const CANDIDATES = [
  process.env.CONSTRUCT_APP,
  ...(WINDOWS ? [
    join(homedir(), 'AppData', 'Local', 'Programs', 'Crestron Construct', 'Crestron Construct.exe'),
  ] : [
    `${homedir()}/Applications/Crestron Construct.app/Contents/MacOS/Crestron Construct`,
    '/Applications/Crestron Construct.app/Contents/MacOS/Crestron Construct',
  ]),
].filter(Boolean) as string[];

export function constructPath(): string {
  const found = CANDIDATES.find(p => existsSync(p));
  if (!found) throw new Error(`Crestron Construct not found. Checked: ${CANDIDATES.join(', ')}`);
  return found;
}

const sleep = (ms: number) => Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, ms);

function powershell(command: string): string {
  return execFileSync('powershell', ['-NoProfile', '-Command', command], { stdio: 'pipe' }).toString().trim();
}

function constructProcesses(): { pid: number; ppid: number }[] {
  const output = WINDOWS
    ? powershell("Get-CimInstance Win32_Process | Where-Object { $_.ExecutablePath -like '*\\Crestron Construct\\*' } | ForEach-Object { \"$($_.ProcessId) $($_.ParentProcessId)\" }")
    // comm = executable only, so a shell whose command line mentions the app path does not match.
    : execFileSync('ps', ['-axo', 'pid=,ppid=,comm='], { stdio: 'pipe' }).toString().split('\n')
        .filter(line => line.includes('Crestron Construct.app/')).join('\n');
  return output.split('\n').filter(line => line.trim()).map(line => {
    const [pid, ppid] = line.trim().split(/\s+/).map(Number);
    return { pid, ppid };
  });
}

function commandLine(pid: number): string {
  try {
    return WINDOWS
      ? powershell(`(Get-CimInstance Win32_Process -Filter 'ProcessId=${pid}').CommandLine`)
      : execFileSync('ps', ['-o', 'command=', '-p', String(pid)], { stdio: 'pipe' }).toString();
  } catch { return ''; }  // process already gone
}

// The Playwright agents (planner/generator/healer) drive the page through the test MCP server, which only
// hooks browser contexts that Playwright itself creates. Electron's context is not one of them, so hook it here.
// Uses a Playwright internal (lib/mcp/test/browserBackend); re-check after upgrading @playwright/test.
function attachAgentTools(testInfo: unknown, app: ElectronApplication) {
  try {
    const backend = require(join(dirname(require.resolve('playwright/package.json')), 'lib/mcp/test/browserBackend.js'));
    (testInfo as any)._onCustomMessageCallback = backend.createCustomMessageHandler(testInfo, app.context());
  } catch (error) {
    console.warn(`[construct fixture] Agent tools not attached: ${error}`);
  }
}

// An agent session that ended with browser_close keeps its Playwright worker (and Construct) alive.
// Close only Constructs started by Playwright; never touch a Robot or manual instance.
function startedByPlaywright(pid: number, ppid: number): boolean {
  // Windows: Playwright starts Electron through a cmd.exe that exits at once, so only its launch arguments identify it.
  if (WINDOWS) return commandLine(pid).includes('"--inspect=0"');
  return ppid !== process.pid && commandLine(ppid).includes('playwright/lib/worker/workerProcessEntry');
}

// Windows: because of that cmd.exe Playwright cannot stop the real app. If the worker dies first, Construct stays open
// and shows "EPIPE: broken pipe". This watcher outlives the worker and closes the Construct it started.
async function closeWithWorker(app: ElectronApplication) {
  const appPid = await app.evaluate(() => process.pid);
  const script = `
    const alive = pid => { try { process.kill(pid, 0); return true; } catch { return false; } };
    setInterval(() => {
      if (!alive(${appPid})) process.exit();
      if (alive(${process.pid})) return;
      require('child_process').spawnSync('taskkill', ['/PID', '${appPid}', '/T', '/F'], { windowsHide: true });
      process.exit();
    }, 300);`;
  spawn(process.execPath, ['-e', script], {
    detached: true, stdio: 'ignore', windowsHide: true, env: { ...process.env, ELECTRON_RUN_AS_NODE: '1' },
  }).unref();
  return () => { try { execFileSync('taskkill', ['/PID', String(appPid), '/T', '/F'], { stdio: 'pipe' }); } catch { /* already closed */ } };
}

function closeLeftoverAgentConstruct() {
  const all = constructProcesses();
  const targets = new Set<number>();
  for (const { pid, ppid } of all) {
    if (!startedByPlaywright(pid, ppid)) continue;
    console.warn(`[construct fixture] Closing leftover agent Construct (pid ${pid})`);
    targets.add(pid);
    // The .NET backend (resources/bin/CrestronConstruct, port 8001) can outlive the Electron main process.
    all.filter(p => p.ppid === pid).forEach(p => targets.add(p.pid));
  }
  if (!targets.size) return;
  const signal = (sig: NodeJS.Signals) => targets.forEach(t => { try { process.kill(t, sig); } catch { /* gone */ } });
  signal('SIGTERM');
  sleep(WINDOWS ? 1_000 : 5_000);
  signal('SIGKILL');  // Electron does not always exit on SIGTERM.
  const deadline = Date.now() + 10_000;
  while (constructProcesses().length && Date.now() < deadline) sleep(1_000);
}

export const test = base.extend<{ electronApp: ElectronApplication }>({
  electronApp: async ({}, use, testInfo) => {
    closeLeftoverAgentConstruct();
    if (constructProcesses().length) throw new Error('Crestron Construct is already running. Close it first (second instance hangs).');
    // VS Code starts the MCP server with ELECTRON_RUN_AS_NODE=1; inherited, it makes Construct start as plain Node.
    const env = Object.fromEntries(
      Object.entries(process.env).filter(([k, v]) => k !== 'ELECTRON_RUN_AS_NODE' && v !== undefined),
    ) as Record<string, string>;
    // Same macOS-only V8 crash fix as the Robot launch (SIGBUS on Intel builds under Rosetta); CRASH_FLAG=off disables it.
    const args = WINDOWS || process.env.CRASH_FLAG === 'off' ? [] : ['--js-flags=--single-threaded'];
    const app = await electron.launch({ executablePath: constructPath(), args, env, timeout: 90_000 });
    const forceClose = WINDOWS ? await closeWithWorker(app) : () => {};
    attachAgentTools(testInfo, app);
    await use(app);
    await app.close().catch(() => {});
    forceClose();
  },
  page: async ({ electronApp }, use) => {
    // Startup page is ready when #OpenExistingSolution exists (same check as the Robot code).
    const deadline = Date.now() + 120_000;
    let ready: Page | undefined;
    while (!ready && Date.now() < deadline) {
      for (const w of electronApp.windows()) {
        if (await w.locator('#OpenExistingSolution').count().catch(() => 0)) { ready = w; break; }
      }
      if (!ready) await new Promise(r => setTimeout(r, 500));
    }
    if (!ready) throw new Error('Construct start page (#OpenExistingSolution) not ready in 120 s.');
    await use(ready);
  },
});

export { expect } from '@playwright/test';
