import { updateCommandMetadata } from "@raycast/api";
import { getTodayReminders } from "swift:../swift/AppleReminders";
import { isToday, isOverdue } from "./helpers";

export default async function Command() {
  const reminders = await getTodayReminders();

  const todayReminders = reminders.filter(
    (r: { dueDate?: string }) =>
      r.dueDate && (isToday(r.dueDate) || isOverdue(r.dueDate)),
  );
  const done = todayReminders.filter(
    (r: { isCompleted: boolean }) => r.isCompleted,
  ).length;
  const remaining = todayReminders.filter(
    (r: { isCompleted: boolean }) => !r.isCompleted,
  ).length;

  const allDone = remaining === 0 && done > 0;
  const noReminders = remaining === 0 && done === 0;

  let subtitle: string;
  if (allDone) {
    subtitle = "🎉 All done! Great work today.";
  } else if (noReminders) {
    subtitle = "No reminders due today";
  } else {
    subtitle = `○: ${remaining}  ◉: ${done}`;
  }

  await updateCommandMetadata({ subtitle });
}
