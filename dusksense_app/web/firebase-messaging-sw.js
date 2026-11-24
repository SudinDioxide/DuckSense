// DuskSense Firebase Cloud Messaging Service Worker
importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyAHmQAxCuxNPFzJZMrnMR7pGguErtiSs5w',
  appId: '1:283340609153:web:8c47ddc4b91b91236b5f80',
  messagingSenderId: '283340609153',
  projectId: 'ducksense-app',
  authDomain: 'ducksense-app.firebaseapp.com',
  databaseURL: 'https://ducksense-app-default-rtdb.asia-southeast1.firebasedatabase.app',
  storageBucket: 'ducksense-app.firebasestorage.app',
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage(function(payload) {
  console.log('[DuskSense FCM SW] Received background message:', payload);
  const title = payload.notification?.title || payload.data?.title || 'DuskSense Coop Alert';
  const options = {
    body: payload.notification?.body || payload.data?.message || 'Coop anomaly detected.',
    icon: '/icons/Icon-192.png',
    badge: '/favicon.png',
    vibrate: [200, 100, 200],
    tag: 'ducksense-alert-' + Date.now(),
  };

  return self.registration.showNotification(title, options);
});
