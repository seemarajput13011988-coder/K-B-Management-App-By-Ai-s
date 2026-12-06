import { getApp, getApps, initializeApp } from 'firebase/app';
import {
  browserLocalPersistence,
  getAuth,
  setPersistence,
  type Auth,
} from 'firebase/auth';

// Public Firebase web-app configuration for the existing K&B project.
// These values identify the web app; authorization is enforced by Firebase.
const firebaseConfig = {
  apiKey: 'AIzaSyAuJuFA1I06aSJ1AyHhVA86ws8c_cX1ZC8',
  authDomain: 'kandb-net-sevice.firebaseapp.com',
  projectId: 'kandb-net-sevice',
  storageBucket: 'kandb-net-sevice.firebasestorage.app',
  messagingSenderId: '847932976304',
  appId: '1:847932976304:web:87148565df2a329a5f9f75',
};

const app = getApps().length ? getApp() : initializeApp(firebaseConfig);
export const customerAuth: Auth = getAuth(app);
export const persistCustomerSession = () =>
  setPersistence(customerAuth, browserLocalPersistence);
