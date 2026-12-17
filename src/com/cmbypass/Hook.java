package com.cmbypass;

import de.robv.android.xposed.IXposedHookLoadPackage;
import de.robv.android.xposed.XC_MethodHook;
import de.robv.android.xposed.XC_MethodReplacement;
import de.robv.android.xposed.XposedBridge;
import de.robv.android.xposed.XposedHelpers;
import de.robv.android.xposed.callbacks.XC_LoadPackage;

/**
 * Vector / LSPosed module for Crédit Mutuel (com.cm_prod.bad).
 *
 * DexGuard builds a new security state via o.aea.aUx(...) and reports a
 * detected root/tamper/emulator state through o.adW$Aux.AUx(o.adZ, long).
 * Keeping the previous state and swallowing the report leaves the app in its
 * normal state without hiding root from the rest of the system.
 */
public class Hook implements IXposedHookLoadPackage {
    private static final String TARGET_PACKAGE = "com.cm_prod.bad";
    private static final boolean DEBUG = false;

    private static int stateHits = 0;
    private static int reportHits = 0;

    @Override
    public void handleLoadPackage(XC_LoadPackage.LoadPackageParam lpparam) {
        if (!TARGET_PACKAGE.equals(lpparam.packageName)) {
            return;
        }
        hookStateFactory(lpparam.classLoader);
        hookDetectionReport(lpparam.classLoader);
    }

    /**
     * o.aea.aUx(previous, root, tamper, emulator, mask, marker)
     * returns the updated state. Returning the previous instance keeps the
     * state flow at (false, false, false).
     */
    private static void hookStateFactory(ClassLoader classLoader) {
        try {
            XposedHelpers.findAndHookMethod(
                "o.aea",
                classLoader,
                "aUx",
                "o.aea",
                boolean.class,
                boolean.class,
                boolean.class,
                int.class,
                Object.class,
                new XC_MethodReplacement() {
                    @Override
                    protected Object replaceHookedMethod(XC_MethodHook.MethodHookParam param) {
                        if (DEBUG && stateHits < 5) {
                            stateHits++;
                            XposedBridge.log("CMBypass: suppressed o.aea.aUx #" + stateHits);
                        }
                        return param.args[0];
                    }
                }
            );
        } catch (Throwable t) {
            XposedBridge.log("CMBypass: failed to hook state factory: " + t);
        }
    }

    /**
     * o.adW$Aux.AUx(o.adZ, long) sends the silent ACRA report.
     * Replacing it with null prevents DEVICE_ROOTED / DEXGURD50140 reports.
     */
    private static void hookDetectionReport(ClassLoader classLoader) {
        try {
            Class<?> enumType = classLoader.loadClass("o.adZ");
            XposedHelpers.findAndHookMethod(
                "o.adW$Aux",
                classLoader,
                "AUx",
                enumType,
                long.class,
                new XC_MethodReplacement() {
                    @Override
                    protected Object replaceHookedMethod(XC_MethodHook.MethodHookParam param) {
                        if (DEBUG && reportHits < 3) {
                            reportHits++;
                            XposedBridge.log("CMBypass: suppressed detection report #" + reportHits);
                        }
                        return null;
                    }
                }
            );
        } catch (Throwable t) {
            XposedBridge.log("CMBypass: failed to hook detection report: " + t);
        }
    }
}
