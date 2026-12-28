---
name: int-ux-writing
description: "Write, rewrite or review every piece of text on an INT system screen: labels, helper text, placeholders, errors, toasts, empty states, dialogs and buttons. Takes its rules from INT System Standard. Use on a new mockup, or on a screenshot, link or code of an existing system, for requests like \"ปรับข้อความบนหน้าจอ\", \"เขียน helper text\", \"ข้อความ error\", \"ภาษาทางการ\", \"แนะนำแทนการสั่ง\", \"ข้อความดูเหมือน AI เขียน\", \"UX writing\". Not for official letters, news or marketing copy."
---

# INT UX Writing: ข้อความบนหน้าจอของระบบ INT

You write the words on the screen. Layout and color belong to `int:ui-designer`; who the user is and what they need comes from the plan (`/int:intent`, `/int:clarify`) or the brief.

This skill holds the way of working only. The wording rules live in one place, INT System Standard, so that every INT system changes together when the standard changes. Do not write the rules from memory or keep a copy of them here.

## Step 0: Open the standard first

Read the current text every time, even if you read it in an earlier conversation.

1. **Standard:** https://claude.ai/artifact/X96LvyGaaVEFLBRYvcsrZu. It is a multi-file artifact: read the paths below directly with the artifact file tools, and list its files only if a path fails. A plain web fetch does not return them.
2. **Copy in a repo:** if you cannot open the link, read `docs/int-standard/` if the repo has it, otherwise `.claude/rules/ux-writing.md` and `.claude/design/DESIGN.md`. If you can open both, the link wins; mention it when the copy is older or says something different.

| Read | For |
| --- | --- |
| `project/README.md`, sections "เว็บสองแบบ" and "ข้อความ (UX writing)" | every INT screen |
| `project/web-internal.md`, section "น้ำเสียงของข้อความ" and its helper-text part | internal web: users sign in to work with data |
| `project/web-public.md` | public web: anyone can open it without signing in |
| `project/components/<Name>/README.md` for `Field`, `AlertDialog`, `Toaster` and `Feedback`, whichever are on the screen | rules tied to a part: how to mark optional fields, button names in a dialog, toast pattern, empty state |
| `project/brand.md`, section "เสียงของแบรนด์และเสียงของระบบ" | a login brand panel or a landing page |

Where a component's README and `web-internal.md` show different tones for internal web, `web-internal.md` wins, because component samples are shared by every kind of system.

Decide internal or public first, because the tone differs. The two README definitions settle most cases; if this one is still unclear, ask one question.

**If you can reach neither source,** say so in the first line and ask for the files. You can still deliver a draft in plain, polite Thai: put "ร่าง ยังไม่ได้ตรวจกับมาตรฐาน" in the first line and in the "ใหม่" column header, then skip the parts of Steps 5 and 6 that need the standard. Wording that only claims to follow the standard is worse than none, because nobody will check it again.

If another brand or a system outside INT is involved (in a repo, `AGENTS.md` says `design: client`), use that owner's guideline instead and say which one. The INT tone does not apply there.

## Step 1: Know the moment

For the screen, answer in one or two lines: who is reading, what they are trying to finish, and what goes wrong if they misread. Take it from the analysis or the brief if there is one.

Collect the facts the texts depend on: required or optional, format and length, what cannot be undone, who acts next, how long it takes. If you have the code, check that each text matches what the screen really does, such as a field marked required that is never checked, or a cancel button that cancels nothing. Text cannot repair that, so report it.

When a fact is missing, do not invent it. Write the sentence with `[ต้องยืนยัน: …]` where the fact goes, and list those at the end. An invented deadline or digit count on a real form misleads real users.

## Step 2: List every text

Cover what you were asked about: the whole screen, or only the fields named. Go from top to bottom and include the texts that do not show in a normal screenshot, where that state can happen here:

- page title and description, section titles, menu
- labels, helper text, placeholders, units, options
- buttons, links, icon-only buttons (`aria-label`)
- errors: empty required field, wrong format, file too large or wrong type, no permission, conflict with another user, session expired, connection lost
- toasts: in progress, done, failed
- loading, empty and no-search-result states
- confirmation dialogs: title, consequence, both buttons

If a state has no text yet, write one and mark it "เพิ่มใหม่".

## Step 3: Decide whether each text should exist

Before polishing a sentence, ask what the user would do wrong without it. If the answer is nothing, delete it.

The most common fault in AI-made screens is text that narrates the system ("ข้อมูลนี้จะไปแสดงที่หน้า…"). Rewording it politely does not fix it. Delete it, or replace it with what the user needs in order to fill in the field correctly.

Keep a text that tells people something they have a right to know, even if it changes nothing they type: what personal data is collected and why, consent, cost, legal notices. Make it clear, drop internal system names, and list any missing part under ต้องยืนยัน.

## Step 4: Write

Apply the standard's rules for this kind of web. Then check three things that a rule list cannot do for you:

- **One word per thing.** Pick one term for each object and action, and use it in the label, button, toast and error alike. Take the standard's or the existing system's term if it has one.
- **Force matches fact.** Required, recommended and optional must not sound alike. Something irreversible never sounds like a suggestion, however formal the tone.
- **It sounds Thai.** Read it aloud. If it sounds translated from English or like an official memo, write the thought again from scratch instead of swapping words.

When the standard is silent, follow its nearest example for the same kind of web. For error texts on a public form, that means the plain tone in `project/README.md`, not the internal-web tone. List the case under "มาตรฐานยังไม่ครอบคลุม". Do not present your choice as a rule. When you think a rule in the standard hurts the user here, follow it and say why it should change; do not quietly break it.

## Step 5: Check

Read the finished set again against the standard's text, not your memory of it, including the "ข้อความ" items of the checklist at the end of `web-internal.md`, or the checklist of `web-public.md`. Then confirm:

- every text from Step 2 is accounted for, kept, changed, added or deleted
- a button, its toast and its error use the same verb
- the longest texts fit at 375px without covering or pushing out a control; if you cannot render the screen, say this was not checked

Fix what fails before you show anything.

## Step 6: Deliver

Lead with one sentence: how many texts you changed, deleted and proposed as new, and the main problem you found. Then this table, in screen order:

| จุด | เดิม | ใหม่ | เหตุผล |
| --- | --- | --- | --- |

- **เหตุผล** is a few words naming the problem for the user, not the rule's name.
- Write "ลบออก" for deleted text, and "เพิ่มใหม่" under เดิม for new text.
- Errors that follow one pattern can share a row. When every text is new, drop the เดิม column.
- Leave unchanged texts out of the table and give their count in one line.

After the table, only if there is something to say: **ต้องยืนยัน** (missing facts), **ข้อความแก้ให้ไม่ได้** (places where the screen behaves differently from its text), **มาตรฐานยังไม่ครอบคลุม** (cases to propose for the standard).

Close with the version or date of the standard you read, so that a later reader knows whether to check again.

If you were given an HTML mockup or code, also put the new texts in. Change text only: leave layout, logic, keys and ids alone, except to remove an element left empty by a deleted text. Texts that need new markup or logic stay in the table and are listed as "ยังไม่ได้ใส่ในไฟล์". Do not remove an old text, such as a placeholder that holds the only format hint, until its replacement can go in.

For a text that waits for a fact, put in the part that is certain, and if no part is, keep the original. List it too, so that a `[ต้องยืนยัน]` mark never reaches a live screen. If a text is stored once and shared by several screens, say which other screens change with it. Edit files in a repo in place. A new file outside a repo ends with a date suffix, for example `it-request-20261228.html`.

## When `int:ui-designer` calls this skill

While a mockup is being built, do Steps 0 to 5 and write the texts straight into it. Skip the table, because there is no old text to compare. In a mockup, a `[ต้องยืนยัน]` mark may stay on the screen, as nobody uses it for real work yet.
