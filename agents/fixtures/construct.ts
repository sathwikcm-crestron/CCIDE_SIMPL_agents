import { test as base, _electron as electron, ElectronApplication, Page } from '@playwright/test';
import { execSync } from 'child_process';
import { existsSync } from 'fs';
import { homedir } from 'os';
import { dirname, join } from 'path';

// Crestron Construct is an Electron app; Playwright must launch it in Electron mode
// (connecting to an already running app via CDP fails: "Browser context management is not supported").
const CANDIDATES = [
  process.env.CONSTRUCT_APP,
  `${homedir()}/Applications/Crestron Construct.app/Contents/MacOS/Crestron Construct`,
  '/Applications/Crestron Construct.app/Contents/MacOS/Crestron Construct',
].filter(Boolean) as string[];

export function constructPath(): string {
  const found = CANDIDATES.find(p => existsSync(p));
  if (!found) throw new Error(`Crestron Construct not found. Checked: ${CANDIDATES.join(', ')}`);
  return found;
}

function constructRunning(): boolean {
  try { execSync('pgrep -f "Crestron Construct.app/Contents/MacOS/Crestron Construct"', { stdio: 'pipe' }); return true; }
  catch { return false; }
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
// Close only Constructs whose parent is another Playwright worker; never touch a Robot or manual instance.
function closeLeftoverAgentConstruct() {
  let pids: string[] = [];
  try { pids = execSync('pgrep -f "Crestron Construct.app/Contents/MacOS/Crestron Construct"', { stdio: 'pipe' }).toString().trim().split('\n'); }
  catch { return; }
  const targets: number[] = [];
  for (const pid of pids.filter(Boolean)) {
    try {
      const ppid = execSync(`ps -o ppid= -p ${pid}`, { stdio: 'pipe' }).toString().trim();
      const parent = execSync(`ps -o command= -p ${ppid}`, { stdio: 'pipe' }).toString();
      if (Number(ppid) !== process.pid && parent.includes('playwright/lib/worker/workerProcessEntry')) {
        console.warn(`[construct fixture] Closing leftover agent Construct (pid ${pid})`);
        targets.push(Number(pid));
        // The .NET backend (Resources/bin/CrestronConstruct, port 8001) can outlive the Electron main process.
        try { targets.push(...execSync(`pgrep -P ${pid}`, { stdio: 'pipe' }).toString().trim().split('\n').filter(Boolean).map(Number)); } catch { /* none */ }
      }
    } catch { /* process already gone */ }
  }
  if (!targets.length) return;
  const signal = (sig: NodeJS.Signals) => targets.forEach(t => { try { process.kill(t, sig); } catch { /* gone */ } });
  signal('SIGTERM');
  execSync('sleep 5');
  signal('SIGKILL');  // Electron does not always exit on SIGTERM.
  const deadline = Date.now() + 10_000;
  while (constructRunning() && Date.now() < deadline) execSync('sleep 1');
}

export const test = base.extend<{ electronApp: ElectronApplication }>({
  electronApp: async ({}, use, testInfo) => {
    closeLeftoverAgentConstruct();
    if (constructRunning()) throw new Error('Crestron Construct is already running. Close it first (second instance hangs).');
    // VS Code starts the MCP server with ELECTRON_RUN_AS_NODE=1; inherited, it makes Construct start as plain Node.
    const env = Object.fromEntries(
      Object.entries(process.env).filter(([k, v]) => k !== 'ELECTRON_RUN_AS_NODE' && v !== undefined),
    ) as Record<string, string>;
    // Same V8 crash fix as the Robot launch (SIGBUS on Intel builds under Rosetta); CRASH_FLAG=off disables it.
    const args = process.env.CRASH_FLAG === 'off' ? [] : ['--js-flags=--single-threaded'];
    const app = await electron.launch({ executablePath: constructPath(), args, env, timeout: 90_000 });
    attachAgentTools(testInfo, app);
    await use(app);
    await app.close().catch(() => {});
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
