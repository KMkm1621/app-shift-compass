'use client';

import { ResourcePage } from '../../components/admin/ResourcePage';
import { productionLines } from '../../lib/admin/resources';

export default function Page() {
  return <ResourcePage resource={productionLines} />;
}
