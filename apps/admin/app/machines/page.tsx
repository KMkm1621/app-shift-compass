'use client';

import { ResourcePage } from '../../components/admin/ResourcePage';
import { machines } from '../../lib/admin/resources';

export default function Page() {
  return <ResourcePage resource={machines} />;
}
