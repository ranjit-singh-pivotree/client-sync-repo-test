# Shopify App Template - Extension only

This is a template for building an [extension-only Shopify app](https://shopify.dev/docs/apps/build/app-extensions/build-extension-only-app). It contains the basics for building a Shopify app that uses only app extensions.

This template doesn't include a server or the ability to embed a page in the Shopify Admin. If you want either of these capabilities, choose the [Remix app template](https://github.com/Shopify/shopify-app-template-remix) instead.

Whether you choose to use this template or another one, you can use your preferred package manager and the Shopify CLI with [these steps](#installing-the-template).

## Benefits

Shopify apps are built on a variety of Shopify tools to create a great merchant experience. The [create an app](https://shopify.dev/docs/apps/getting-started/create) tutorial in our developer documentation will guide you through creating a Shopify app.

This app template does little more than install the CLI and scaffold a repository.

## Getting started

### Requirements

1. You must [download and install Node.js](https://nodejs.org/en/download/) if you don't already have it.
1. You must [create a Shopify partner account](https://partners.shopify.com/signup) if you don’t have one.
1. You must create a store for testing if you don't have one, either a [development store](https://help.shopify.com/en/partners/dashboard/development-stores#create-a-development-store) or a [Shopify Plus sandbox store](https://help.shopify.com/en/partners/dashboard/managing-stores/plus-sandbox-store).

### Installing the template

This template can be installed using your preferred package manager:

Using yarn:

```shell
yarn create @shopify/app
```

Using npm:

```shell
npm init @shopify/app@latest
```

Using pnpm:

```shell
pnpm create @shopify/app@latest
```

This will clone the template and install the required dependencies.

#### Local Development

[The Shopify CLI](https://shopify.dev/docs/apps/tools/cli) connects to an app in your Partners dashboard. It provides environment variables and runs commands in parallel.

You can develop locally using your preferred package manager. Run one of the following commands from the root of your app.

Using yarn:

```shell
yarn dev
```

Using npm:

```shell
npm run dev
```

Using pnpm:

```shell
pnpm run dev
```

Open the URL generated in your console. Once you grant permission to the app, you can start development (such as generating extensions).

## CI/CD: one-time setup for dev/staging/production deploys

This repo ships with GitHub Actions workflows (`.github/workflows/deploy-*.yml`, `test*.yml`, `validate-config.yml`) that deploy and validate this app across three environments: **dev**, **staging**, and **production**. Each environment is a separate Shopify app, but only **one** `shopify.app.toml` is maintained — its `client_id` and `name` fields are patched in place at the start of every deploy/validate run (via `scripts/render-app-config.sh`) from that environment's own GitHub Environment variables, rather than keeping a separate config file per environment. Before the pipelines will work, set up the following once per environment:

1. **Generate an App Automation Token** for each environment's Shopify app, from the Dev Dashboard (app → Settings → App Automation Token). Each token is scoped to only the app it was created for.

2. **Create three GitHub Environments** in this repo's Settings → Environments: `dev`, `staging`, `production`. In each one, set:
   - A secret named `SHOPIFY_APP_AUTOMATION_TOKEN` with that environment's token value.
   - Variables named `CLIENT_ID` and `APP_NAME` with that environment's app's actual `client_id` and name.

   Same names in all three environments — GitHub Environments give each one its own value, so the workflows automatically pick up the right ones for whichever environment they're deploying to. The `dev` environment's values should match what's already committed in `shopify.app.toml` (the render step is a no-op there); `staging`/`production` are where the substitution actually changes anything.

3. **Deploy:**
   - Pushing to `develop` deploys to **dev** automatically.
   - `staging` and `production` are deploy-on-demand via the "Run workflow" button (Actions tab) or `gh workflow run deploy-staging.yml` / `deploy-prod.yml`. Production also requires being on `main` or a tag.
   - Each deploy uses `--allow-updates` only by default (never deletes extensions/config on stores). To intentionally delete something, use the `allow_deletes` input on a manual run.

4. **Validation:** every PR touching `shopify.app.toml`, `scripts/render-app-config.sh`, or `extensions/**` renders and validates the config against all three environments' variables automatically (`shopify app config validate --json`), so a change that breaks staging or production's values is caught even though only one file is ever committed.

## Developer resources

- [Introduction to Shopify apps](https://shopify.dev/docs/apps/getting-started)
- [App extensions](https://shopify.dev/docs/apps/build/app-extensions)
- [Extension only apps](https://shopify.dev/docs/apps/build/app-extensions/build-extension-only-app)
- [Shopify CLI](https://shopify.dev/docs/apps/tools/cli)
