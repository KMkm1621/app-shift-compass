'use client';

import { ResourcePage } from '../../components/admin/ResourcePage';
import { reports } from '../../lib/admin/resources';

export default function Page() {
  return <ResourcePage resource={reports} />;
}
