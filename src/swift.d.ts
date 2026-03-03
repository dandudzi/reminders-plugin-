declare module "swift:../swift/AppleReminders" {
  export function getTodayReminders(): Promise<
    {
      id: string;
      title: string;
      isCompleted: boolean;
      dueDate?: string;
      completionDate?: string;
      list?: { id: string; title: string; color: string };
    }[]
  >;
}

declare module "swift:../../swift/AppleReminders" {
  export function getTodayReminders(): Promise<
    {
      id: string;
      title: string;
      isCompleted: boolean;
      dueDate?: string;
      completionDate?: string;
      list?: { id: string; title: string; color: string };
    }[]
  >;
}
