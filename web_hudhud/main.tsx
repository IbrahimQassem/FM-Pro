import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { PublicHome } from '@/public-home';
import '@/styles.css';
import { parseCatalogBootstrap } from './lib/seo';

const initial = document.getElementById('public-catalog');
const initialCatalog = parseCatalogBootstrap(initial?.textContent);
initial?.remove();

const root = document.getElementById('root');
if (!root) throw new Error('Application root is missing.');

createRoot(root).render(
  <StrictMode>
    <PublicHome initialCatalog={initialCatalog} />
  </StrictMode>,
);
