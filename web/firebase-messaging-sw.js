importScripts("https://www.gstatic.com/firebasejs/9.22.1/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/9.22.1/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyDYBeY_zHGFDEo6fZMctlUt9THazhRAaAY",
  authDomain: "unishare-sheersh.firebaseapp.com",
  databaseURL: "https://unishare-sheersh-default-rtdb.firebaseio.com",
  projectId: "unishare-sheersh",
  storageBucket: "unishare-sheersh.firebasestorage.app",
  messagingSenderId: "648089645835",
  appId: "1:648089645835:web:673e61a5b44a1bf905e80e"
});

const messaging = firebase.messaging();

// Handle background messages
messaging.onBackgroundMessage((payload) => {
  console.log("[firebase-messaging-sw.js] Received background message ", payload);
  
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: "/icons/Icon-192.png",
    data: payload.data
  };

  return self.registration.showNotification(notificationTitle, notificationOptions);
});
