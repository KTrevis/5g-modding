# Publish the Kanto wiki

The [release workflow](../updates/DEPLOYMENT.md) publishes the site automatically.
Use the following procedure for a manual recovery.

The production site is https://k5-wiki.pages.dev/. Run `npm ci` in
`wiki/` and sign in with `npx wrangler@4.177.0 login --scopes account:read user:read pages:write`.
Run `./deploy` to rebuild and publish the current checkout to production.
Only `dist-beta/` is uploaded. Local changes are included, even on a feature branch.
Git pushes do not trigger a deployment.
The script tests the launch worker and builds the standalone browser client.
The build checks the worker, routes, WebAssembly module and mod package before upload.
Keep the guide-only `dist/` and loopback player out of production.
The worker opens Play and Download at midnight in Paris on January 1, 2027.
It displays the GitHub link once the repository is publicly accessible.
