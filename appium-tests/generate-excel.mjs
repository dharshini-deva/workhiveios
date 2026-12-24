import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { ALL_TEST_CASES } from './testCases400.mjs';
import { APPIUM_SERVER, getCapabilities } from './capabilities.mjs';

const require = createRequire(import.meta.url);
// Resolve exceljs locally if installed, or fall back to backend tests node_modules (zero extra disk usage)
let ExcelJS;
try {
  ExcelJS = require('exceljs');
} catch {
  ExcelJS = require('/Applications/XAMPP/xamppfiles/htdocs/Workhive_backend-main/tests/node_modules/exceljs');
}

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const REPORTS_DIR = path.join(__dirname, 'reports');
fs.mkdirSync(REPORTS_DIR, { recursive: true });

const COLORS = {
  yellow: 'FFFDB913',
  yellowSoft: 'FFFFF8E1',
  dark: 'FF222222',
  muted: 'FF4A4A4A',
  white: 'FFFFFFFF',
  border: 'FFE5E5E5',
  passBg: 'FFE8F5E9',
  passText: 'FF1B5E20',
  failBg: 'FFFFEBEE',
  failText: 'FFB71C1C',
  skipBg: 'FFFFF3CD',
  skipText: 'FF7A5200',
  notRunBg: 'FFF5F5F5',
  notRunText: 'FF555555',
  p0Bg: 'FFFFEBEE',
  p0Text: 'FFB71C1C',
  p1Bg: 'FFFFF3CD',
  p1Text: 'FF7A5200',
  p2Bg: 'FFE3F2FD',
  p2Text: 'FF0D47A1',
};

function border() {
  const side = { style: 'thin', color: { argb: COLORS.border } };
  return { top: side, left: side, bottom: side, right: side };
}

function banner(sheet, title, subtitle, cols) {
  sheet.mergeCells(1, 1, 1, cols);
  const t = sheet.getCell(1, 1);
  t.value = title;
  t.font = { size: 16, bold: true, color: { argb: COLORS.dark } };
  t.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: COLORS.yellow } };
  t.alignment = { vertical: 'middle', horizontal: 'left', indent: 1 };
  sheet.getRow(1).height = 32;

  sheet.mergeCells(2, 1, 2, cols);
  const s = sheet.getCell(2, 1);
  s.value = subtitle;
  s.font = { size: 10, italic: true, color: { argb: COLORS.muted } };
  s.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: COLORS.yellowSoft } };
  s.alignment = { vertical: 'middle', horizontal: 'left', indent: 1 };
  sheet.getRow(2).height = 20;
}

export async function writeIosExcelReport(cases, meta = {}) {
  const now = new Date().toISOString();
  const wb = new ExcelJS.Workbook();
  wb.creator = 'WorkHive iOS Appium QA Suite';
  wb.created = new Date();

  const total = cases.length;
  const passed = cases.filter((c) => c.status === 'PASS').length;
  const failed = cases.filter((c) => c.status === 'FAIL').length;
  const skipped = cases.filter((c) => c.status === 'SKIP').length;
  const notRun = cases.filter((c) => c.status === 'NOT RUN').length;
  const automated = cases.filter((c) => c.automated).length;

  // 1. Summary Sheet
  const summary = wb.addWorksheet('Summary');
  banner(
    summary,
    'WorkHive iOS — Appium E2E Test Report (400 Test Cases)',
    `Bundle: App.MyFirstProject | Device: ${meta.deviceName || 'iPhone 17 Pro'} | Mode: ${meta.executionMode || 'Catalog Generated'} | Generated: ${now}`,
    2
  );
  const summaryRows = [
    ['App Bundle ID', 'App.MyFirstProject'],
    ['Target Device', meta.deviceName || 'iPhone 17 Pro (iOS 26.2)'],
    ['Execution Mode', meta.executionMode || '400-Case Catalog Generated (Appium Live Pending)'],
    ['Total Test Cases', total],
    ['Automated (XCUITest)', automated],
    ['Catalog / Manual-Ready', total - automated],
    ['Executed — Passed', passed],
    ['Executed — Failed', failed],
    ['Executed — Skipped', skipped],
    ['Not Run', notRun],
    ['Pass Rate (executed only)', passed + failed > 0 ? `${((passed / (passed + failed)) * 100).toFixed(1)}%` : 'N/A'],
    ['Generated At', now],
  ];
  const h = summary.getRow(4);
  ['Metric', 'Value'].forEach((label, idx) => {
    const cell = h.getCell(idx + 1);
    cell.value = label;
    cell.font = { bold: true, color: { argb: COLORS.dark } };
    cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: COLORS.yellow } };
    cell.border = border();
  });
  summary.getRow(4).height = 22;
  summaryRows.forEach(([k, v], i) => {
    const row = summary.getRow(5 + i);
    const bg = i % 2 === 0 ? COLORS.white : COLORS.yellowSoft;
    row.getCell(1).value = k;
    row.getCell(2).value = v;
    row.getCell(1).font = { bold: true, color: { argb: COLORS.dark } };
    row.getCell(2).font = { color: { argb: COLORS.dark } };
    for (let c = 1; c <= 2; c += 1) {
      row.getCell(c).fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: bg } };
      row.getCell(c).border = border();
      row.getCell(c).alignment = { vertical: 'middle', indent: 1 };
    }
    row.height = 20;
  });
  summary.getColumn(1).width = 34;
  summary.getColumn(2).width = 52;

  // 2. Module Breakdown Sheet
  const modSheet = wb.addWorksheet('Module Breakdown');
  banner(modSheet, 'Test Case Breakdown by Module', 'Exact distribution of the 400 iOS Appium test cases', 7);
  const modHeaders = ['Module', 'Total', 'Automated', 'Pass', 'Fail', 'Skip', 'Not Run'];
  modHeaders.forEach((label, i) => {
    const cell = modSheet.getRow(4).getCell(i + 1);
    cell.value = label;
    cell.font = { bold: true, color: { argb: COLORS.dark } };
    cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: COLORS.yellow } };
    cell.border = border();
    cell.alignment = { vertical: 'middle', horizontal: i === 0 ? 'left' : 'center' };
    modSheet.getColumn(i + 1).width = i === 0 ? 24 : 13;
  });
  const modules = [...new Set(cases.map((c) => c.module))];
  modules.forEach((mod, idx) => {
    const group = cases.filter((c) => c.module === mod);
    const row = modSheet.getRow(5 + idx);
    const vals = [
      mod,
      group.length,
      group.filter((c) => c.automated).length,
      group.filter((c) => c.status === 'PASS').length,
      group.filter((c) => c.status === 'FAIL').length,
      group.filter((c) => c.status === 'SKIP').length,
      group.filter((c) => c.status === 'NOT RUN').length,
    ];
    vals.forEach((v, ci) => {
      const cell = row.getCell(ci + 1);
      cell.value = v;
      cell.font = { bold: ci === 0, color: { argb: COLORS.dark } };
      cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: idx % 2 === 0 ? COLORS.white : COLORS.yellowSoft } };
      cell.border = border();
      cell.alignment = { vertical: 'middle', horizontal: ci === 0 ? 'left' : 'center' };
    });
  });

  // 3. All 400 Test Cases Sheet
  const tcSheet = wb.addWorksheet('400 Test Cases');
  banner(tcSheet, 'WorkHive iOS — 400 E2E & QA Test Cases', 'Complete coverage across Launch, Auth, Admin, Director, Manager, HR, Employee, Chatbot, and Theme/NFR', 14);
  const cols = [
    { header: 'ID', key: 'id', width: 13, align: 'center' },
    { header: 'Role', key: 'role', width: 11, align: 'center' },
    { header: 'Module', key: 'module', width: 17 },
    { header: 'Screen', key: 'screen', width: 24 },
    { header: 'Priority', key: 'priority', width: 9, align: 'center' },
    { header: 'Type', key: 'type', width: 13, align: 'center' },
    { header: 'Test Case Title', key: 'title', width: 44 },
    { header: 'Preconditions', key: 'preconditions', width: 28 },
    { header: 'Steps', key: 'steps', width: 34 },
    { header: 'Expected Result', key: 'expected', width: 38 },
    { header: 'Automation', key: 'automationStatus', width: 20, align: 'center' },
    { header: 'Status', key: 'status', width: 12, align: 'center' },
    { header: 'Duration (ms)', key: 'durationMs', width: 13, align: 'right' },
    { header: 'Notes / Error', key: 'notes', width: 34 },
  ];
  cols.forEach((col, i) => {
    const cell = tcSheet.getRow(4).getCell(i + 1);
    cell.value = col.header;
    cell.font = { bold: true, size: 10, color: { argb: COLORS.dark } };
    cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: COLORS.yellow } };
    cell.border = border();
    cell.alignment = { vertical: 'middle', horizontal: col.align || 'left', wrapText: true };
    tcSheet.getColumn(i + 1).width = col.width;
  });
  tcSheet.getRow(4).height = 25;

  cases.forEach((tc, rIdx) => {
    const row = tcSheet.getRow(5 + rIdx);
    const zebra = rIdx % 2 === 0 ? COLORS.white : 'FFFAFAFA';
    cols.forEach((col, cIdx) => {
      const cell = row.getCell(cIdx + 1);
      cell.value = tc[col.key] ?? '';
      cell.font = { size: 9.5, color: { argb: COLORS.dark } };
      cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: zebra } };
      cell.border = border();
      cell.alignment = { vertical: 'top', horizontal: col.align || 'left', wrapText: true };

      if (col.key === 'status') {
        const st = String(tc.status).toUpperCase();
        const style =
          st === 'PASS'
            ? [COLORS.passBg, COLORS.passText]
            : st === 'FAIL'
              ? [COLORS.failBg, COLORS.failText]
              : st === 'SKIP'
                ? [COLORS.skipBg, COLORS.skipText]
                : [COLORS.notRunBg, COLORS.notRunText];
        cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: style[0] } };
        cell.font = { size: 9.5, bold: true, color: { argb: style[1] } };
        cell.alignment = { vertical: 'middle', horizontal: 'center' };
      } else if (col.key === 'priority') {
        const pr = String(tc.priority).toUpperCase();
        const style = pr === 'P0' ? [COLORS.p0Bg, COLORS.p0Text] : pr === 'P1' ? [COLORS.p1Bg, COLORS.p1Text] : [COLORS.p2Bg, COLORS.p2Text];
        cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: style[0] } };
        cell.font = { size: 9.5, bold: true, color: { argb: style[1] } };
        cell.alignment = { vertical: 'middle', horizontal: 'center' };
      }
    });
  });

  tcSheet.views = [{ state: 'frozen', ySplit: 4 }];
  tcSheet.autoFilter = {
    from: { row: 4, column: 1 },
    to: { row: 4 + cases.length, column: cols.length },
  };

  // 4. Appium Capabilities Sheet
  const capSheet = wb.addWorksheet('Appium Capabilities');
  banner(capSheet, 'Appium XCUITest Capabilities & Server Config', 'Used locally and in GitHub Actions macos-latest workflow', 2);
  const capEntries = [
    ['Server URL', `${APPIUM_SERVER.protocol}://${APPIUM_SERVER.hostname}:${APPIUM_SERVER.port}${APPIUM_SERVER.path}`],
    ...Object.entries(getCapabilities()).map(([k, v]) => [k, v === undefined ? '(auto / optional)' : String(v)]),
  ];
  capEntries.forEach(([k, v], i) => {
    const row = capSheet.getRow(4 + i);
    row.getCell(1).value = k;
    row.getCell(2).value = v;
    row.getCell(1).font = { bold: true, color: { argb: COLORS.dark } };
    row.getCell(2).font = { color: { argb: COLORS.dark } };
    for (let c = 1; c <= 2; c += 1) {
      row.getCell(c).fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: i % 2 === 0 ? COLORS.white : COLORS.yellowSoft } };
      row.getCell(c).border = border();
    }
  });
  capSheet.getColumn(1).width = 34;
  capSheet.getColumn(2).width = 58;

  const outPath = path.join(REPORTS_DIR, 'ios-appium-400-test-cases-report.xlsx');
  await wb.xlsx.writeFile(outPath);
  fs.writeFileSync(
    path.join(REPORTS_DIR, 'appium-results.json'),
    JSON.stringify({ generatedAt: now, meta, total, passed, failed, skipped, notRun, cases }, null, 2),
    'utf8'
  );
  return outPath;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  writeIosExcelReport(ALL_TEST_CASES, {
    deviceName: process.env.IOS_DEVICE_NAME || 'iPhone 17 Pro (iOS 26.2)',
    executionMode: '400-Case Catalog Generated (run npm run test:appium with Appium server for live execution)',
  }).then((out) => {
    console.log(`Excel report generated (${ALL_TEST_CASES.length} cases): ${out}`);
  });
}
