#ifndef ZAP_DESKTOP_REGISTRATION_H_
#define ZAP_DESKTOP_REGISTRATION_H_
#include <windows.h>
#include <string>
bool SetZapStartup(bool enabled);
bool SetZapSendTo(bool enabled);
std::wstring ZapExecutable();
std::wstring ZapWide(const std::string& text);
#endif
