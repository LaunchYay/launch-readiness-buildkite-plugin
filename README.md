# Launch Readiness Buildkite Plugin

Looks at the page you just deployed the way a stranger, a chat app and a search engine get it, and annotates the build with what to mend: a missing share picture, a `noindex` left from staging, a `robots.txt` that keeps Google out, an empty page without scripts, a canonical address that points to a test host, links that lead to an error.

It only reads. It asks for your page, its picture, its `robots.txt`, its icon and its own links, and sends nothing else anywhere. It needs `python3` on the agent and no install, key or account.

## Example

Add it to the step that deploys:

```yml
steps:
  - label: ":rocket: Deploy"
    command: ./deploy.sh
    plugins:
      - LaunchYay/launch-readiness#v1.0.1:
          url: https://example.com
```

Only warn, and open more of the page's own links:

```yml
steps:
  - command: ./deploy.sh
    plugins:
      - LaunchYay/launch-readiness#v1.0.1:
          url: https://staging.example.com
          links: 60
          fail: false
```

## Configuration

### `url` (Required, string)

The page to look at, once the step's command is done.

### `links` (Optional, integer)

How many of the site's own links to open. Default: `25`.

### `fail` (Optional, boolean)

Whether the step fails when there is something to mend, or when the page couldn't be read. Default: `true`.

### `annotate` (Optional, boolean)

Whether to put the findings above the build. Default: `true`.

## What it says

`MEND` hurts whoever meets your page as a link or a search result, and fails the step. `LOOK` needs your judgment and never fails it. `COULDN'T READ` says nothing about the page itself: it didn't answer, or it turns programs away. The exit code is 1 when there is something to mend, and 2 when the page couldn't be read.

What it looks at, one by one: [launch-readiness](https://github.com/LaunchYay/launch-readiness), the same check for a terminal.

## Developing

```shell
docker run -it --rm -v "$PWD:/plugin:ro" buildkite/plugin-linter --id LaunchYay/launch-readiness
docker run -it --rm -v "$PWD:/plugin:ro" buildkite/plugin-tester
```

Made by [LaunchYay](https://launchyay.com), a launch platform where founders launch their products together every Tuesday. The check is for any page, launched anywhere.

MIT licence.
