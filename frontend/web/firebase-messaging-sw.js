importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyDRuBmraO9rcEhfyLCAEcwJU4XjNHtI9jI",
  authDomain: "task-management-c629b-321f7.firebaseapp.com",
  projectId: "task-management-c629b-321f7",
  storageBucket: "task-management-c629b-321f7.firebasestorage.app",
  messagingSenderId: "413898953753",
  appId: "1:413898953753:web:c2296157e532ac19160688"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log("Received background message: ", payload);
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: "/favicon.png"
  };

  return self.registration.showNotification(
    notificationTitle,
    notificationOptions
  );
});
