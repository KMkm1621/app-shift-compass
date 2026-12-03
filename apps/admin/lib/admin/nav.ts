import type { NavItem } from './types';

export const NAV: NavItem[] = [
  { href: '/', label: 'Dashboard', icon: 'dashboard' },
  { href: '/time-stamps/', label: 'Stempel', icon: 'clock' },
  { href: '/machines/', label: 'Maschinen', icon: 'box' },
  { href: '/lines/', label: 'Linien', icon: 'layers' },
  { href: '/shift-slots/', label: 'Schichtplan', icon: 'calendar' },
  { href: '/reports/', label: 'Berichte', icon: 'file' },
  { href: '/messages/', label: 'Nachrichten', icon: 'message' },
  { href: '/faults/', label: 'Störungen', icon: 'alert' },
  { href: '/users/', label: 'Users', icon: 'users' },
  { href: '/settings/', label: 'Account', icon: 'settings' },
];
