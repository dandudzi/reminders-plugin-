import { useCachedPromise } from "@raycast/utils";
import { getTodayReminders } from "swift:../../swift/AppleReminders";

export type ReminderItem = {
  id: string;
  title: string;
  isCompleted: boolean;
  dueDate?: string;
  completionDate?: string;
  list?: { id: string; title: string; color: string };
};

export function useReminders() {
  const { data, isLoading, revalidate } = useCachedPromise(getTodayReminders, [], {
    keepPreviousData: true,
  });

  return {
    reminders: (data as ReminderItem[] | undefined) ?? [],
    isLoading,
    revalidate,
  };
}
