'use client';

import { ResourcePage } from '../../components/admin/ResourcePage';
import { shiftSlots } from '../../lib/admin/resources';

export default function Page() {
  return <ResourcePage resource={shiftSlots} />;
}
