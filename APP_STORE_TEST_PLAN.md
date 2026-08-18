# Levelup App Store Test Plan

Use this checklist before every TestFlight or App Store upload.

## Launch And Onboarding
- [ ] Fresh install opens onboarding video and tap skips it.
- [ ] Onboarding card navigation works forward one screen at a time.
- [ ] Skip button skips only the current onboarding card.
- [ ] Notification permission appears only on the reminders card.
- [ ] Focus area selection saves default and custom areas.
- [ ] Custom area can be named, assigned an icon, and selected.
- [ ] Vision entry screen lets the keyboard dismiss without zooming or resetting onboarding.
- [ ] Name/login screen accepts guest, Google, and Apple paths.
- [ ] After first onboarding completion, Lucy message opens and guides user to Goals.

## Authentication And Account
- [ ] Guest mode works with no sample goals/tasks/visions prefilled.
- [ ] Google sign-in succeeds and profile image appears only inside Account settings.
- [ ] Apple sign-in succeeds after Apple capability and Firebase provider are enabled.
- [ ] Sign out returns to a valid guest/local state.
- [ ] Reset account clears visions, goals, tasks, routines, reflections, and local history.
- [ ] Delete account is visible in Account settings and requires confirmation.

## Home
- [ ] Week strip starts on Monday and can swipe left/right smoothly.
- [ ] Selected day changes visible tasks without losing week progress indicators.
- [ ] Task completion updates Today's Progress immediately.
- [ ] Completed tasks remain in place unless user manually reorders them.
- [ ] Swipe right completes/uncompletes a task.
- [ ] Swipe left exposes edit, delete, and move-to-next-day actions.
- [ ] Long press allows task reorder with haptic feedback.
- [ ] Morning and evening routine blocks can be created, hidden, edited, and reordered.
- [ ] Deleting a routine hides the routine block without deleting saved habits.
- [ ] 66 Day Challenge updates from all morning and evening habits.
- [ ] Calendar opens from Home and shows tasks, history, and goal deadlines.

## Goals
- [ ] Active/Completed segmented control works.
- [ ] Life area filters reflect onboarding-selected/default/custom areas.
- [ ] New goal can be created without an initial task.
- [ ] Life area chips use the same style as the rest of the app.
- [ ] Goal cards are two per row, square, and use selected color safely.
- [ ] Editing goal color does not crash.
- [ ] Free account blocks creation of a fourth active goal behind paywall.

## Future Me
- [ ] Current Me and Future Visualization images are square and can be added/removed.
- [ ] "Who am I becoming?" is editable through the Future Identity edit flow.
- [ ] Identity pillars reflect selected onboarding life areas.
- [ ] Identity pillar detail shows related goals in a forward/progress timeline.
- [ ] Letter to your future self can save draft, save final, edit, delete, and schedule reminder.
- [ ] Saved future letter opens read-only from notification.

## Motivate
- [ ] Category filters are alphabetical and filter all activities/videos correctly.
- [ ] Daily quote card displays correctly.
- [ ] Box breathing runs 4 rounds and ends with a completion state.
- [ ] Focus session starts, pauses on tap, resumes, completes, and handles landscape.
- [ ] 5-4-3-2-1 Reset supports Clear and Save.
- [ ] Daily reflection supports mood, questions, weekly navigation, save, and keyboard dismiss.
- [ ] From Lucy videos scroll horizontally, play with sound, close, and swipe-up opens TikTok.
- [ ] Science Based tags open separate explanation screens.

## Notifications And Widgets
- [ ] Lucy notification opt-ins are readable in both font modes.
- [ ] Max two Lucy notifications per day are scheduled.
- [ ] 16:00 no-progress notification appears only if no task/goal was completed.
- [ ] Future letter reminder opens the saved letter read-only.
- [ ] iOS widgets appear in widget gallery.
- [ ] Quote widget has one background layer and readable text.
- [ ] Tasks widget shows tasks without clipped title and can complete a visible task.

## Paywall And Store
- [ ] Paywall appears for Pro-only features and fourth active goal.
- [ ] FREE code unlock path can be tested without purchase.
- [ ] StoreKit products load from App Store Connect sandbox.
- [ ] Annual and monthly plans show correct prices.
- [ ] Continue with levelup. pro starts Apple purchase flow.
- [ ] Restore purchase works.
- [ ] Privacy Policy link opens https://levelupbylucy.com/privacy.

## Release Checks
- [ ] No hardcoded API keys or secrets in committed files.
- [ ] Bundle display name is `levelup.`.
- [ ] App icon displays correctly on simulator/device.
- [ ] App builds Release for iOS device.
- [ ] Archive validates in Xcode.
- [ ] TestFlight upload succeeds or only reports non-blocking Firebase dSYM warnings.
