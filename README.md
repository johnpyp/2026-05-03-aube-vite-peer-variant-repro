# Aube Vite Peer Variant Repro

This repro has one workspace package, `packages/z-app`.

The dependency graph is:

- root package: `vite@5.4.21`
- `packages/z-app`: `vite@8.0.10`
- `packages/z-app`: `@tailwindcss/vite@4.1.18`

`@tailwindcss/vite@4.1.18` has a `vite` peer range of `^5.2.0 || ^6 || ^7`, so
`z-app`'s `vite@8.0.10` is an invalid peer version. The relevant difference is
how each package manager links the installed peer variant:

- Bun resolves `@tailwindcss/vite`'s internal `vite` to `8.0.10`
- pnpm resolves `@tailwindcss/vite`'s internal `vite` to `8.0.10` and warns
- Aube resolves `@tailwindcss/vite`'s internal `vite` to root `vite@5.4.21`

That means Aube links a direct dependency of `z-app` to a peer variant for a
different package's peer provider.

## Reproduce

```sh
./compare-installers.sh
```

The repo intentionally does not contain `pnpm-workspace.yaml`; the comparison
script writes that file only for the pnpm phase. The Aube phase runs without
`pnpm-workspace.yaml`, so the result is not caused by Aube reading pnpm
workspace settings.

Observed with Aube 1.7.0, Bun 1.3.12, and pnpm 10.25.0:

```txt
== aube ==
{
  appViteVersion: '8.0.10',
  tailwindViteVersion: '4.1.18',
  tailwindPeerViteVersion: '5.4.21',
  tailwindLink: '/.../node_modules/.aube/@tailwindcss+vite@4.1.18_vite@5.4.21_lightningcss@1.32.0_/node_modules/@tailwindcss/vite'
}
inspect exit: 1

== bun ==
{
  appViteVersion: '8.0.10',
  tailwindViteVersion: '4.1.18',
  tailwindPeerViteVersion: '8.0.10',
  tailwindLink: '/.../node_modules/.bun/@tailwindcss+vite@4.1.18+27eba2e2f11d58c3/node_modules/@tailwindcss/vite'
}
inspect exit: 0

== pnpm ==
{
  appViteVersion: '8.0.10',
  tailwindViteVersion: '4.1.18',
  tailwindPeerViteVersion: '8.0.10',
  tailwindLink: '/.../node_modules/.pnpm/@tailwindcss+vite@4.1.18_vite@8.0.10_jiti@2.6.1_/node_modules/@tailwindcss/vite'
}
inspect exit: 0
```

For the Aube-only repro:

```sh
./repro.sh
```

This removes `bun.lock` and `pnpm-lock.yaml`, installs with Aube from package
manifests, then runs the same inspection. It also removes `pnpm-workspace.yaml`
before installing. This is not a Bun-lock import issue or a pnpm-workspace
settings issue.
