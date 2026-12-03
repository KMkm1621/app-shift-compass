import type { Metadata } from 'next';

import { AdminApp } from '../components/admin/AdminApp';
import { APP_NAME } from '../lib/app-meta';
import './app-theme.css';
import './motion.css';
import './admin-kit.css';
import './globals.css';

export const metadata: Metadata = {
  title: `${APP_NAME} admin`,
  description: `Admin panel for ${APP_NAME}`,
  robots: { index: false, follow: false },
};

// app-theme.css carries the mobile app's colours, fonts and radius (FlutterGo
// rewrites it before every build); admin-kit.css builds the panel's look on it.
// <AdminApp> signs admins in and draws the sidebar around every page.
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="de" data-motion-style="soft" data-adm-nav="rail" data-adm-tone="canvas" data-adm-density="compact" data-adm-cards="elevated" data-adm-header="plain" data-adm-stats="spark" data-adm-tables="cards" data-adm-gate="split" data-adm-tempo="standard" data-adm-curve="soft" data-adm-travel="subtle" data-adm-rhythm="even" data-adm-enter="scale">
      <body>
        <AdminApp>{children}</AdminApp>
      </body>
    </html>
  );
}
