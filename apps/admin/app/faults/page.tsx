'use client';

import { ResourcePage } from '../../components/admin/ResourcePage';
import { faults } from '../../lib/admin/resources';

export default function Page() {
  return <ResourcePage resource={faults} />;
}
