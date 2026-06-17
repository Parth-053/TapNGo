import { ConfigService } from '@nestjs/config';
import { cert, getApps, initializeApp, App } from 'firebase-admin/app';

export function initializeFirebase(configService: ConfigService): App {
  const existingApp = getApps()[0];

  if (existingApp) {
    return existingApp;
  }

  const privateKey = configService
    .getOrThrow<string>('FIREBASE_PRIVATE_KEY')
    .replace(/\\n/g, '\n');

  return initializeApp({
    credential: cert({
      projectId: configService.getOrThrow<string>('FIREBASE_PROJECT_ID'),
      clientEmail: configService.getOrThrow<string>('FIREBASE_CLIENT_EMAIL'),
      privateKey,
    }),
  });
}
