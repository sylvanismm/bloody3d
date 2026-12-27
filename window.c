// What the desktop window needs from Windows itself. Elsewhere these do nothing.
#ifdef _WIN32
#include <windows.h>
#include <dwmapi.h>

// Lets go of the console that Windows opens for a program started with a double-click. A console
// that a shell also uses is left alone.
void bloody3d_drop_console(void) {
    DWORD users[2];
    if (GetConsoleProcessList(users, 2) == 1) FreeConsole();
}

static BOOL CALLBACK dress(HWND w, LPARAM unused) {
    (void)unused;
    // The title bar takes the color of the top of the picture. Older Windows versions ignore this.
    COLORREF bar = RGB(243, 243, 243), ink = RGB(12, 12, 12);
    DwmSetWindowAttribute(w, 35 /* DWMWA_CAPTION_COLOR */, &bar, sizeof bar);
    DwmSetWindowAttribute(w, 36 /* DWMWA_TEXT_COLOR */, &ink, sizeof ink);
    // The icon is there once set-icon.ps1 has added it to the program.
    HINSTANCE self = GetModuleHandleW(NULL);
    SendMessageW(w, WM_SETICON, ICON_BIG, (LPARAM)LoadImageW(self, MAKEINTRESOURCEW(1), IMAGE_ICON, GetSystemMetrics(SM_CXICON), GetSystemMetrics(SM_CYICON), LR_SHARED));
    SendMessageW(w, WM_SETICON, ICON_SMALL, (LPARAM)LoadImageW(self, MAKEINTRESOURCEW(1), IMAGE_ICON, GetSystemMetrics(SM_CXSMICON), GetSystemMetrics(SM_CYSMICON), LR_SHARED));
    return TRUE;
}
void bloody3d_dress_window(void) { EnumThreadWindows(GetCurrentThreadId(), dress, 0); }
#else
void bloody3d_drop_console(void) {}
void bloody3d_dress_window(void) {}
#endif
