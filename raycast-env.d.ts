/// <reference types="@raycast/api">

/* 🚧 🚧 🚧
 * This file is auto-generated from the extension's manifest.
 * Do not modify manually. Instead, update the `package.json` file.
 * 🚧 🚧 🚧 */

/* eslint-disable @typescript-eslint/ban-types */

type ExtensionPreferences = {}

/** Preferences accessible in all the extension's commands */
declare type Preferences = ExtensionPreferences

declare namespace Preferences {
  /** Preferences accessible in the `today-reminders` command */
  export type TodayReminders = ExtensionPreferences & {}
}

declare namespace Arguments {
  /** Arguments passed to the `today-reminders` command */
  export type TodayReminders = {}
}

declare module "swift:*/AppleReminders" {
  export function getTodayReminders(): Promise<any[]>;

  export class SwiftError extends Error {
    stderr: string;
    stdout: string;
  }
}