# Levelup Functional Specification

This document describes the current intended behavior of the Swift Levelup app.

## Global Shell
- The app has four main tabs: Home, Goals, Future Me, and Motivate.
- The bottom navigation uses the Apple-style glass menu.
- Header area includes the levelup. logo, Lucy avatar, and user/account button.
- Lucy opens as an overlay message, not as a separate tab.
- Settings are split into Account, Notifications, and About.
- The app supports guest usage, Google login, and Apple login.
- Haptics provide a light response for taps and stronger feedback for selected interactions.

## Onboarding
- Starts with a fullscreen onboarding video. Tapping the video skips it.
- Cards explain the vision -> goals -> daily tasks logic, Lucy, focus areas, reminders, and login.
- Each card has Skip, which advances by one card only.
- Notification permission is requested only on the reminders card.
- User selects life areas from default options and can add custom areas with a custom icon.
- User can enter "Who am I becoming?" and life-area visions for the selected areas.
- User enters name and can continue with Google, Apple, or Guest.
- On first app entry, Lucy opens a welcome message and guides the user to create a first goal.

## Home
- Shows greeting: `Hello, {name}!` and a short subtitle.
- Weekly strip shows the current week from Monday to Sunday and can be swiped between weeks/days.
- Selecting a day updates the progress card, routines, and task list for that day.
- Today's Progress shows completed tasks, total tasks, percent, streak, and weekly progress.
- The progress ring uses the same completion color logic as task progress.
- Today's Tasks contains, in order: morning routine block, daily tasks, evening routine block.
- Routine blocks have a title, time marker, habit icons, add/edit/delete controls, and can be reordered.
- Deleting a routine hides the routine block; it does not delete the individual saved habits.
- Daily tasks can be completed, uncompleted, edited, deleted, moved to tomorrow, and reordered.
- Long press starts reorder mode for tasks and habits.
- 66 Day Challenge is based on completing all morning and evening habits for a day.
- Calendar shows task history and goal deadlines.

## Goals
- Shows Active and Completed views.
- Active/Completed selector uses the native Apple-style segmented control.
- Life area filters are sourced from onboarding-selected/default/custom areas.
- Active goals are displayed as square cards, two per row.
- Goal cards show life area, goal title, deadline, and a black circular progress graph.
- Goal card colors can be selected from app-compatible color options.
- Users can create goals with or without an initial task.
- Free users can have up to three active goals; the fourth active goal opens the paywall.
- Completed goals show a trophy banner and can be filtered by life area.

## Add/Edit Goal
- User can enter goal title, deadline, life area, priority/type where available, and task schedule.
- Life area options match the user's selected/custom areas.
- User can add tasks manually or trigger Pro AI generation.
- Tasks may be one-time, daily, or selected days with repeat end date where applicable.
- Goal can be saved even if no task has been added.
- Editing a goal supports changing its color and details without losing existing tasks.

## Future Me
- Main card contains current image, future visualization image, "Who am I becoming?", and identity pillars.
- Images are changed by tapping the image frame; existing images can be removed with the image close button.
- Identity pillars are the same concept as life areas selected in onboarding.
- Each pillar shows an icon, label, and the user's vision for that area.
- Opening a pillar shows related goals and a forward/progress timeline.
- Future letter card opens the "Letter to your future self" flow.

## Letter To Your Future Self
- User can write a draft letter and choose delivery method: in-app or email.
- Email delivery is Pro-gated.
- User chooses reminder date and time.
- User can save draft or save final letter.
- If a final letter exists, the screen opens in read-only preview mode with Edit and Delete actions.
- The in-app reminder notification opens the saved letter in read-only mode.

## Motivate
- Top filters are alphabetical and filter all motivate content by category.
- Daily Quote is a static quote card.
- Box Breathing opens a dedicated breathing session.
- Daily Reflection opens a reflection editor.
- 5 Min Focus Session lets the user choose duration and start a fullscreen timer.
- 5-4-3-2-1 Reset opens a grounding exercise with Clear and Save.
- Ikigai opens the Ikigai visual page.
- From Lucy is a horizontal video section using cloud-hosted video content and thumbnails.
- Videos open fullscreen, play with sound, can be closed, and swipe up routes to TikTok.
- Science Based tags open activity-specific explanation pages.

## Daily Reflection
- Shows a weekly strip similar to Home.
- User selects a mood from sad to happy.
- User answers three questions:
  - How did you feel today?
  - What went well today?
  - What did I learn about myself?
  - What is one small step for tomorrow?
- Entries are saved by date and should be reviewable historically.
- Keyboard must dismiss cleanly without zooming or shifting the view.

## Box Breathing
- Default session is 4 rounds.
- Each side of the square lasts 4 seconds: inhale, hold, exhale, hold.
- A light travels along the rounded square path.
- Haptics intensify during inhale and taper during exhale.
- User can pause/resume and end session.
- Session has a visible completion state.

## Focus Session
- User can choose preset or custom duration.
- Fullscreen timer shows a circular progress path and time remaining.
- Tapping the timer pauses/resumes.
- A visible pause button is available in portrait.
- Landscape mode resizes the circle to fit fully on screen.
- Completed focus sessions show a completion state.
- Live Activity/Dynamic Island behavior is intended for future production completion if not already enabled.

## Lucy
- Lucy is the in-app coach and appears as avatar and overlay message.
- First-run Lucy message welcomes the user and points to creating the first goal.
- Lucy notifications are rule-based and limited to avoid spam.
- Lucy can send daily/weekly nudges based on task completion, inactivity, streak, and new content.
- Lucy video content can be updated from cloud storage without shipping a new app build.

## Paywall
- Pro unlocks unlimited goals, AI features, in-app notifications, AI Coach Lucy, and advanced statistics.
- Free users can have up to three active goals and basic local features.
- Paywall is required for Pro-only actions and fourth active goal.
- Purchase flow must use Apple In-App Purchase/StoreKit for App Store builds.
- Promo code `FREE` can be used for local/testing unlock.
