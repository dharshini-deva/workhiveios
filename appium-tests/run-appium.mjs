import { remote } from 'webdriverio';
import { APPIUM_SERVER, getCapabilities } from './capabilities.mjs';
import { ALL_TEST_CASES } from './testCases400.mjs';
import { writeIosExcelReport } from './generate-excel.mjs';

const cases = ALL_TEST_CASES.map((tc) => ({ ...tc }));
const caseMap = new Map(cases.map((tc) => [tc.id, tc]));

const ADMIN_EMAIL = process.env.E2E_ADMIN_EMAIL || '';
const ADMIN_PASSWORD = process.env.E2E_ADMIN_PASSWORD || '';

async function execCase(id, fn) {
  const tc = caseMap.get(id);
  if (!tc) return;
  const started = Date.now();
  try {
    const note = await fn();
    tc.status = 'PASS';
    tc.durationMs = Date.now() - started;
    tc.notes = note || 'Passed via Appium XCUITest';
    console.log(`[PASS] ${id} - ${tc.title} (${tc.durationMs}ms)`);
  } catch (err) {
    if (err && err.code === 'SKIP_TEST') {
      tc.status = 'SKIP';
      tc.durationMs = Date.now() - started;
      tc.notes = err.message;
      console.log(`[SKIP] ${id} - ${tc.title}: ${err.message}`);
      return;
    }
    tc.status = 'FAIL';
    tc.durationMs = Date.now() - started;
    tc.notes = (err instanceof Error ? err.message : String(err)).slice(0, 400);
    console.error(`[FAIL] ${id} - ${tc.title}: ${tc.notes}`);
  }
}

function skip(msg) {
  const e = new Error(msg);
  e.code = 'SKIP_TEST';
  return e;
}

async function main() {
  const caps = getCapabilities();
  const cleanCaps = Object.fromEntries(Object.entries(caps).filter(([, v]) => v !== undefined));
  let driver;

  try {
    console.log('Connecting to Appium server:', APPIUM_SERVER, cleanCaps);
    driver = await remote({
      ...APPIUM_SERVER,
      capabilities: cleanCaps,
      connectionRetryTimeout: 120000,
      connectionRetryCount: 2,
    });

    const bundleId = cleanCaps['appium:bundleId'];

    await execCase('WH-IOS-001', async () => {
      await driver.activateApp(bundleId);
      const src = await driver.getPageSource();
      if (!src || src.length < 50) throw new Error('Empty page source after launch');
      return `Activated ${bundleId}`;
    });

    await execCase('WH-IOS-002', async () => {
      const img = await driver.$('-ios class chain:**/XCUIElementTypeImage');
      await img.waitForDisplayed({ timeout: 10000 });
      return 'Home image element visible';
    });

    await execCase('WH-IOS-003', async () => {
      const btn = await driver.$('~Get Started');
      await btn.waitForDisplayed({ timeout: 10000 });
      const enabled = await btn.isEnabled();
      if (!enabled) throw new Error('Get Started button disabled');
      return 'Get Started visible and enabled';
    });

    await execCase('WH-IOS-005', async () => {
      const win = await driver.getWindowRect();
      return `Home viewport ${win.width}x${win.height}`;
    });

    await execCase('WH-IOS-011', async () => {
      const win = await driver.getWindowRect();
      if (win.width < 320 || win.height < 568) throw new Error(`Unexpected size ${win.width}x${win.height}`);
      return `Layout fits ${win.width}x${win.height}`;
    });

    await execCase('WH-IOS-015', async () => {
      const btn = await driver.$('~Get Started');
      const size = await btn.getSize();
      if (size.height < 44) throw new Error(`Button height ${size.height}pt < 44pt`);
      return `Get Started height = ${size.height}pt`;
    });

    await execCase('WH-IOS-017', async () => {
      const b64 = await driver.takeScreenshot();
      if (!b64 || b64.length < 100) throw new Error('Screenshot failed');
      return `Captured screenshot (${b64.length} chars base64)`;
    });

    await execCase('WH-IOS-004', async () => {
      const btn = await driver.$('~Get Started');
      await btn.click();
      const title = await driver.$('-ios predicate string:label CONTAINS "Welcome to WorkHive"');
      await title.waitForDisplayed({ timeout: 10000 });
      return 'Navigated to LoginView';
    });

    await execCase('WH-IOS-021', async () => {
      const title = await driver.$('-ios predicate string:label CONTAINS "Welcome to WorkHive"');
      await title.waitForDisplayed({ timeout: 8000 });
      return 'Welcome to WorkHive visible';
    });

    await execCase('WH-IOS-022', async () => {
      const roleMenu = await driver.$('-ios predicate string:label CONTAINS "Select Role"');
      await roleMenu.waitForDisplayed({ timeout: 8000 });
      return 'Role Selection menu visible';
    });

    await execCase('WH-IOS-023', async () => {
      const field = await driver.$('-ios class chain:**/XCUIElementTypeTextField');
      await field.waitForDisplayed({ timeout: 8000 });
      return 'Email TextField visible';
    });

    await execCase('WH-IOS-024', async () => {
      const secure = await driver.$('-ios class chain:**/XCUIElementTypeSecureTextField');
      await secure.waitForDisplayed({ timeout: 8000 });
      return 'Password SecureTextField visible';
    });

    await execCase('WH-IOS-025', async () => {
      const loginBtn = await driver.$('~Login');
      await loginBtn.waitForDisplayed({ timeout: 8000 });
      if (!(await loginBtn.isEnabled())) throw new Error('Login button disabled');
      return 'Login button visible and enabled';
    });

    await execCase('WH-IOS-031', async () => {
      const terms = await driver.$('-ios predicate string:label CONTAINS "Terms of Service"');
      await terms.waitForDisplayed({ timeout: 8000 });
      return 'Terms of Service link visible';
    });

    await execCase('WH-IOS-032', async () => {
      const roleMenu = await driver.$('-ios predicate string:label CONTAINS "Select Role"');
      await roleMenu.click();
      await driver.pause(500);
      const src = await driver.getPageSource();
      for (const role of ['Admin', 'Director', 'Manager', 'HR', 'Employee']) {
        if (!src.includes(role)) throw new Error(`Missing role option: ${role}`);
      }
      await driver.back().catch(() => {});
      return 'All 5 roles present in Role Selection menu';
    });

    await execCase('WH-IOS-026', async () => {
      const loginBtn = await driver.$('~Login');
      await loginBtn.click();
      const alert = await driver.$('-ios class chain:**/XCUIElementTypeAlert');
      await alert.waitForDisplayed({ timeout: 10000 });
      const okBtn = await driver.$('~Ok');
      if (await okBtn.isExisting()) await okBtn.click();
      return 'Empty submit triggered alert and dismissed cleanly';
    });

    await execCase('WH-IOS-042', async () => {
      if (!ADMIN_EMAIL || !ADMIN_PASSWORD) {
        throw skip('Set E2E_ADMIN_EMAIL and E2E_ADMIN_PASSWORD for live Admin login');
      }
      const roleMenu = await driver.$('-ios predicate string:label CONTAINS "Select Role"');
      await roleMenu.click();
      const adminOption = await driver.$('~Admin');
      await adminOption.click();
      const emailField = await driver.$('-ios class chain:**/XCUIElementTypeTextField');
      await emailField.setValue(ADMIN_EMAIL);
      const passField = await driver.$('-ios class chain:**/XCUIElementTypeSecureTextField');
      await passField.setValue(ADMIN_PASSWORD);
      const loginBtn = await driver.$('~Login');
      await loginBtn.click();
      const welcome = await driver.$('-ios predicate string:label CONTAINS "Welcome Back"');
      await welcome.waitForDisplayed({ timeout: 15000 });
      return 'Admin logged in and dashboard loaded';
    });

    await execCase('WH-IOS-007', async () => {
      await driver.terminateApp(bundleId);
      await driver.activateApp(bundleId);
      const btn = await driver.$('~Get Started');
      await btn.waitForDisplayed({ timeout: 10000 });
      await btn.click();
      const navBack = await driver.$('-ios class chain:**/XCUIElementTypeNavigationBar/**/XCUIElementTypeButton[1]');
      await navBack.click();
      await btn.waitForDisplayed({ timeout: 10000 });
      return 'Back navigation returned to Home screen';
    });

    await execCase('WH-IOS-008', async () => {
      await driver.terminateApp(bundleId);
      await driver.activateApp(bundleId);
      const btn = await driver.$('~Get Started');
      await btn.waitForDisplayed({ timeout: 10000 });
      return 'Cold relaunch succeeded';
    });

    await execCase('WH-IOS-009', async () => {
      await driver.background(3);
      const btn = await driver.$('~Get Started');
      await btn.waitForDisplayed({ timeout: 10000 });
      return 'Foreground resume preserved UI';
    });
  } finally {
    if (driver) {
      await driver.deleteSession().catch(() => {});
    }
  }

  const outPath = await writeIosExcelReport(cases, {
    deviceName: `${cleanCaps['appium:deviceName']} (iOS ${cleanCaps['appium:platformVersion']})`,
    executionMode: 'Live Appium XCUITest Execution (Remaining catalog cases marked NOT RUN)',
  });

  const failed = cases.filter((c) => c.status === 'FAIL').length;
  const passed = cases.filter((c) => c.status === 'PASS').length;
  console.log(`\nExcel report written: ${outPath}`);
  console.log(`Live Results: ${passed} passed, ${failed} failed (total catalog: ${cases.length})`);
  if (failed > 0) process.exitCode = 1;
}

main().catch((err) => {
  console.error('Fatal Appium runner error:', err);
  process.exit(1);
});
