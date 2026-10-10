#ifndef ZAP_DESKTOP_INTEGRATION_H_
#define ZAP_DESKTOP_INTEGRATION_H_
#include <windows.h>
#include <flutter/method_channel.h>
#include <flutter/encodable_value.h>
#include <memory>
#include <optional>
#include <vector>
#include <string>

class DesktopIntegration {
 public:
  DesktopIntegration(HWND window, flutter::BinaryMessenger* messenger);
  ~DesktopIntegration();
  std::optional<LRESULT> Handle(UINT message, WPARAM wparam, LPARAM lparam);
  void FirstFrame();
 private:
  HWND window_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  bool tray_ = false, close_to_tray_ = true, ready_ = false;
  bool force_quit_ = false, first_close_ = true, startup_tray_ = false;
  UINT taskbar_created_;
  NOTIFYICONDATAW icon_{};
  std::wstring open_ = L"Open Zap", settings_ = L"Settings", quit_ = L"Quit";
  std::wstring close_message_ = L"Zap is still running in the system tray. Use the tray menu to quit.";
  std::vector<flutter::EncodableList> pending_;
  bool AddTray();
  void Show();
  void Launch(const std::vector<std::string>& args);
  void SaveBounds();
  void RestoreBounds();
  void Configure(const flutter::EncodableMap& values);
  void Event(const std::string& name);
};
#endif
