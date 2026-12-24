// Exact Appium XCUITest capabilities for local simulator and GitHub Actions (macos-latest)
export function getCapabilities() {
  return {
    platformName: 'iOS',
    'appium:automationName': 'XCUITest',
    'appium:deviceName': process.env.IOS_DEVICE_NAME || 'iPhone 17 Pro',
    'appium:platformVersion': process.env.IOS_PLATFORM_VERSION || '26.2',
    'appium:udid': process.env.IOS_UDID || undefined,
    'appium:bundleId': process.env.IOS_BUNDLE_ID || 'App.MyFirstProject',
    'appium:app': process.env.IOS_APP_PATH || undefined,
    'appium:noReset': process.env.IOS_NO_RESET !== 'false',
    'appium:autoAcceptAlerts': false,
    'appium:wdaLaunchTimeout': 120000,
    'appium:wdaConnectionTimeout': 120000,
    'appium:newCommandTimeout': 180,
    'appium:useNewWDA': false,
  };
}

export const APPIUM_SERVER = {
  protocol: process.env.APPIUM_PROTOCOL || 'http',
  hostname: process.env.APPIUM_HOST || '127.0.0.1',
  port: Number(process.env.APPIUM_PORT || 4723),
  path: process.env.APPIUM_PATH || '/',
};
