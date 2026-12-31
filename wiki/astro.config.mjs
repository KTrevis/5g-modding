import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';
import starlight from '@astrojs/starlight';

export default defineConfig({
  site: 'https://k5-wiki.pages.dev',
  redirects: {
    '/quality-of-life/exploration/': '/quality-of-life/#field-moves',
    '/quality-of-life/training/': '/quality-of-life/#move-reminder',
    '/quality-of-life/masuda/': '/quality-of-life/#enhanced-masuda-method',
    '/quality-of-life/controls/': '/quality-of-life/',
    '/quality-of-life/navdex/': '/navdex/',
  },
  integrations: [
    sitemap({ filter: url => !/^\/dashboard\/?$/.test(new URL(url).pathname) }),
    starlight({
      title: 'Guide',
      markdown: { headingLinks: false },
      components: {
        PageFrame: './src/components/FieldGuide.astro',
        TwoColumnContent: './src/components/Slot.astro',
        ContentPanel: './src/components/Slot.astro',
        MarkdownContent: './src/components/GuideContent.astro',
        PageTitle: './src/components/Empty.astro',
        DraftContentNotice: './src/components/Empty.astro',
        Footer: './src/components/Empty.astro',
        ThemeProvider: './src/components/Empty.astro',
      },
      customCss: ['./src/field-guide.css'],
    }),
  ],
});
