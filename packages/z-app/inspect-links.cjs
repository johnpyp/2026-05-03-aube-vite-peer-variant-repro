const { execFileSync } = require("node:child_process");
const { readFileSync } = require("node:fs");
const { createRequire } = require("node:module");
const { join } = require("node:path");

const appRequire = createRequire(join(__dirname, "package.json"));

function readlink(packageName) {
  return execFileSync("readlink", ["-f", join(__dirname, "node_modules", packageName)], {
    encoding: "utf8",
  }).trim();
}

function packageJson(packageName) {
  return JSON.parse(readFileSync(join(readlink(packageName), "package.json"), "utf8"));
}

function resolvedDependencyPackageJson(fromPackageName, dependencyName) {
  const fromPackagePath = readlink(fromPackageName);
  const dependencyPackageJsonPath = require.resolve(`${dependencyName}/package.json`, {
    paths: [fromPackagePath],
  });
  return require(dependencyPackageJsonPath);
}

const appViteVersion = packageJson("vite").version;
const tailwindViteVersion = packageJson("@tailwindcss/vite").version;
const tailwindPeerViteVersion = resolvedDependencyPackageJson("@tailwindcss/vite", "vite").version;

console.log({
  appViteVersion,
  tailwindViteVersion,
  tailwindPeerViteVersion,
  tailwindLink: readlink("@tailwindcss/vite"),
});

if (appViteVersion !== tailwindPeerViteVersion) {
  process.exitCode = 1;
}
