importScripts("https://www.gstatic.com/firebasejs/9.22.1/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/9.22.1/firebase-messaging-compat.js");

importScripts("firebase-web-config.js");
firebase.initializeApp(self.zapFirebaseWebConfig);

const messaging = firebase.messaging();

// Handle background messages
messaging.onBackgroundMessage((payload) => {
  console.log("[firebase-messaging-sw.js] Received background message ", payload);
  
  const notificationTitle = payload.notification?.title || "Zap";
  const notificationOptions = {
    body: payload.notification?.body || "",
    icon: new URL("icons/Icon-192.png", self.location.href).href,
    data: payload.data
  };

  return self.registration.showNotification(notificationTitle, notificationOptions);
});

