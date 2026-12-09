/// <reference types="@raycast/api">

/* 🚧 🚧 🚧
 * This file is auto-generated from the extension's manifest.
 * Do not modify manually. Instead, update the `package.json` file.
 * 🚧 🚧 🚧 */

/* eslint-disable @typescript-eslint/ban-types */

type ExtensionPreferences = {
  /** Model / Alias - Model name or llm alias (leave empty to use llm default) */
  "model": string,
  /** llm Binary Path - Optional custom path to llm (defaults to ~/.local/bin/llm) */
  "llmPath": string
}

/** Preferences accessible in all the extension's commands */
declare type Preferences = ExtensionPreferences

declare namespace Preferences {
  /** Preferences accessible in the `tidy` command */
  export type Tidy = ExtensionPreferences & {}
  /** Preferences accessible in the `quick-tidy` command */
  export type QuickTidy = ExtensionPreferences & {}
}

declare namespace Arguments {
  /** Arguments passed to the `tidy` command */
  export type Tidy = {}
  /** Arguments passed to the `quick-tidy` command */
  export type QuickTidy = {}
}

