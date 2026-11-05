#include "desktop_integration.h"
#include "desktop_registration.h"
#include "utils.h"
#include "resource.h"
#include <flutter/standard_method_codec.h>
#include <shellapi.h>
#include <algorithm>

using V = flutter::EncodableValue;
using M = flutter::EncodableMap;
constexpr UINT kTrayMessage = WM_APP + 42;
constexpr ULONG_PTR kLaunchMessage = 0x5a4150;
constexpr wchar_t kSettingsKey[] = L"Software\\Zap\\Desktop";
namespace {
bool Flag(const M& map, const char* key, bool fallback) {
  auto it = map.find(V(key));
  return it != map.end() && std::holds_alternative<bool>(it->second)
      ? std::get<bool>(it->second) : fallback;
}
std::string Text(const M& map, const char* key, const char* fallback) {
  auto it = map.find(V(key));
  return it != map.end() && std::holds_alternative<std::string>(it->second)
      ? std::get<std::string>(it->second) : fallback;
}
// The tray follows the taskbar theme: a light tile reads as a bright square on
// a dark taskbar, so dark taskbars get the dark-tile icon.
bool TaskbarUsesLightTheme() {
  DWORD value = 1, size = sizeof(value);
  RegGetValueW(HKEY_CURRENT_USER,
      L"Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize",
      L"SystemUsesLightTheme", RRF_RT_REG_DWORD, nullptr, &value, &size);
  return value != 0;
}
HICON TrayIcon() {
  return LoadIconW(GetModuleHandleW(nullptr), MAKEINTRESOURCEW(
      TaskbarUsesLightTheme() ? IDI_APP_ICON : IDI_APP_ICON_DARK));
}
}
DesktopIntegration::DesktopIntegration(HWND window, flutter::BinaryMessenger* messenger)
    : window_(window), taskbar_created_(RegisterWindowMessageW(L"TaskbarCreated")) {
  channel_ = std::make_unique<flutter::MethodChannel<V>>(messenger, "zap/desktop",
      &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler([this](const auto& call, auto result) {
    const auto* values = call.arguments() ? std::get_if<M>(call.arguments()) : nullptr;
    if (call.method_name() == "configure" && values) {
      Configure(*values); result->Success(V(tray_));
    } else if (call.method_name() == "ready") {
      ready_ = true;
      for (const auto& paths : pending_) channel_->InvokeMethod("launch", std::make_unique<V>(paths));
      pending_.clear(); result->Success();
    } else if (call.method_name() == "setStartup" && values) {
      result->Success(V(SetZapStartup(Flag(*values, "enabled", false))));
    } else if (call.method_name() == "setSendTo" && values) {
      result->Success(V(SetZapSendTo(Flag(*values, "enabled", false))));
    } else if (call.method_name() == "show") {
      Show(); result->Success();
    } else if (call.method_name() == "quit") {
      result->Success(); force_quit_ = true; PostMessageW(window_, WM_CLOSE, 0, 0);
    } else { result->NotImplemented(); }
  });
  auto args = GetCommandLineArguments();
  startup_tray_ = std::find(args.begin(), args.end(), "--tray") != args.end();
  Launch(args);
  RestoreBounds();
}
DesktopIntegration::~DesktopIntegration() {
  if (tray_) Shell_NotifyIconW(NIM_DELETE, &icon_);
}
bool DesktopIntegration::AddTray() {
  icon_.cbSize = sizeof(icon_); icon_.hWnd = window_; icon_.uID = 1;
  icon_.uFlags = NIF_ICON | NIF_MESSAGE | NIF_TIP;
  icon_.uCallbackMessage = kTrayMessage;
  icon_.hIcon = TrayIcon();
  if (!icon_.szTip[0]) wcscpy_s(icon_.szTip, L"Zap");
  tray_ = Shell_NotifyIconW(NIM_ADD, &icon_) != FALSE;
  return tray_;
}
void DesktopIntegration::Configure(const M& values) {
  close_to_tray_ = Flag(values, "closeToTray", true);
  first_close_ = !Flag(values, "explained", false);
  open_ = ZapWide(Text(values, "openLabel", "Open Zap"));
  settings_ = ZapWide(Text(values, "settingsLabel", "Settings"));
  quit_ = ZapWide(Text(values, "quitLabel", "Quit"));
  close_message_ = ZapWide(Text(values, "closeMessage", "Zap is still running in the system tray."));
  auto tip = ZapWide(Text(values, "statusLabel", "Zap — Ready to receive"));
  wcsncpy_s(icon_.szTip, tip.c_str(), _TRUNCATE);
  if (!tray_) AddTray();
  else { icon_.uFlags = NIF_TIP; Shell_NotifyIconW(NIM_MODIFY, &icon_); }
}
void DesktopIntegration::FirstFrame() {
  if (!tray_) AddTray();
  if (!startup_tray_ || !tray_) Show();
}
void DesktopIntegration::Show() {
  ShowWindow(window_, IsIconic(window_) ? SW_RESTORE : SW_SHOW);
  SetForegroundWindow(window_);
}
void DesktopIntegration::Event(const std::string& name) {
  if (ready_) channel_->InvokeMethod(name, nullptr);
  else Show();
}
void DesktopIntegration::Launch(const std::vector<std::string>& args) {
  auto send = std::find(args.begin(), args.end(), "--send");
  if (send == args.end()) return;
  flutter::EncodableList paths;
  for (++send; send != args.end(); ++send) paths.emplace_back(*send);
  if (!paths.empty()) {
    if (ready_) channel_->InvokeMethod("launch", std::make_unique<V>(paths));
    else pending_.push_back(std::move(paths));
  }
}
std::optional<LRESULT> DesktopIntegration::Handle(UINT message, WPARAM wparam, LPARAM lparam) {
  if (message == taskbar_created_) {
    tray_ = false; if (!AddTray()) Show(); return 0;
  }
  if (message == WM_SETTINGCHANGE && lparam &&
      wcscmp(reinterpret_cast<const wchar_t*>(lparam), L"ImmersiveColorSet") == 0) {
    if (tray_) {
      icon_.uFlags = NIF_ICON; icon_.hIcon = TrayIcon();
      Shell_NotifyIconW(NIM_MODIFY, &icon_);
    }
    return std::nullopt;
  }
  if (message == WM_COPYDATA) {
    const auto* data = reinterpret_cast<const COPYDATASTRUCT*>(lparam);
    if (data->dwData != kLaunchMessage || !data->lpData || data->cbData < 2 ||
        data->cbData > 1024 * 1024 || data->cbData % sizeof(wchar_t)) return FALSE;
    auto text = static_cast<const wchar_t*>(data->lpData);
    if (text[data->cbData / sizeof(wchar_t) - 1] != L'\0') return FALSE;
    int count = 0; auto argv = CommandLineToArgvW(text, &count);
    if (!argv) return FALSE;
    std::vector<std::string> args;
    for (int i = 1; i < count; ++i) args.push_back(Utf8FromUtf16(argv[i]));
    LocalFree(argv); Launch(args);
    if (std::find(args.begin(), args.end(), "--tray") == args.end()) Show();
    return TRUE;
  }
  if (message == WM_CLOSE && !force_quit_) {
    SaveBounds();
    if (close_to_tray_ && tray_) {
      ShowWindow(window_, SW_HIDE);
      if (first_close_) {
        first_close_ = false;
        icon_.uFlags = NIF_INFO;
        wcscpy_s(icon_.szInfoTitle, L"Zap");
        wcsncpy_s(icon_.szInfo, close_message_.c_str(), _TRUNCATE);
        icon_.dwInfoFlags = NIIF_INFO;
        Shell_NotifyIconW(NIM_MODIFY, &icon_);
        Event("firstClose");
      }
    } else Event("quitRequest");
    return 0;
  }
  if (message == kTrayMessage) {
    if (lparam == WM_LBUTTONUP || lparam == WM_LBUTTONDBLCLK) Show();
    if (lparam == WM_RBUTTONUP) {
      HMENU menu = CreatePopupMenu();
      AppendMenuW(menu, MF_STRING, 1, open_.c_str());
      AppendMenuW(menu, MF_STRING, 2, settings_.c_str());
      AppendMenuW(menu, MF_STRING, 3, quit_.c_str());
      POINT point; GetCursorPos(&point); SetForegroundWindow(window_);
      int action = TrackPopupMenu(menu, TPM_RETURNCMD | TPM_RIGHTBUTTON,
          point.x, point.y, 0, window_, nullptr);
      DestroyMenu(menu);
      if (action == 1) Show();
      if (action == 2) { Show(); Event("settings"); }
      if (action == 3) { Show(); SaveBounds(); Event("quitRequest"); }
    }
    return 0;
  }
  return std::nullopt;
}
void DesktopIntegration::SaveBounds() {
  WINDOWPLACEMENT placement{sizeof(WINDOWPLACEMENT)};
  if (!GetWindowPlacement(window_, &placement)) return;
  HKEY key;
  if (RegCreateKeyExW(HKEY_CURRENT_USER, kSettingsKey, 0, nullptr, 0,
      KEY_SET_VALUE, nullptr, &key, nullptr) != ERROR_SUCCESS) return;
  auto& rect = placement.rcNormalPosition;
  RegSetValueExW(key, L"Bounds", 0, REG_BINARY,
      reinterpret_cast<const BYTE*>(&rect), sizeof(rect));
  RegCloseKey(key);
}
void DesktopIntegration::RestoreBounds() {
  RECT rect{}; DWORD size = sizeof(rect);
  if (RegGetValueW(HKEY_CURRENT_USER, kSettingsKey, L"Bounds", RRF_RT_REG_BINARY,
      nullptr, &rect, &size) != ERROR_SUCCESS || size != sizeof(rect)) return;
  if (rect.right - rect.left < 400 || rect.bottom - rect.top < 300) return;
  HMONITOR monitor = MonitorFromRect(&rect, MONITOR_DEFAULTTONULL);
  if (!monitor) return;
  MONITORINFO info{sizeof(MONITORINFO)};
  if (!GetMonitorInfoW(monitor, &info)) return;
  int width = std::min(rect.right - rect.left, info.rcWork.right - info.rcWork.left);
  int height = std::min(rect.bottom - rect.top, info.rcWork.bottom - info.rcWork.top);
  int left = std::clamp<int>(rect.left, info.rcWork.left, info.rcWork.right - width);
  int top = std::clamp<int>(rect.top, info.rcWork.top, info.rcWork.bottom - height);
  SetWindowPos(window_, nullptr, left, top, width, height, SWP_NOZORDER | SWP_NOACTIVATE);
}
