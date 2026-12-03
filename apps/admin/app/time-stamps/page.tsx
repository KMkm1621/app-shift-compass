'use client';

import { ResourcePage } from '../../components/admin/ResourcePage';
import { timeStamps } from '../../lib/admin/resources';

export default function Page() {
  return <ResourcePage resource={timeStamps} />;
}
