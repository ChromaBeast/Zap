/// Largest file, and largest batch, a friend can receive through a send
/// request over the internet. Direct sends to your own devices and nearby
/// sends do not go through this path.
const int friendInternetSendLimitBytes = 2 * 1024 * 1024 * 1024;
