package de.robv.android.xposed;
public abstract class XC_MethodReplacement extends XC_MethodHook {
    public XC_MethodReplacement() {}
    protected abstract Object replaceHookedMethod(XC_MethodHook.MethodHookParam param) throws Throwable;
    public static XC_MethodReplacement returnConstant(final Object result) {
        return new XC_MethodReplacement() {
            protected Object replaceHookedMethod(XC_MethodHook.MethodHookParam param) { return result; }
        };
    }
}
