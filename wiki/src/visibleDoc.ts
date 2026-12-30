import { getEntry } from 'astro:content';

// Match Starlight's draft filter for links outside its generated navigation.
export async function visibleDoc(id: string) {
  const entry = await getEntry('docs', id);
  return !!entry && (!entry.data.draft || import.meta.env.MODE !== 'production');
}
