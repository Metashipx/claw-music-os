---
name: event-outreach
description: Fill events by having real, ongoing 1:1 conversations with potential attendees in the artist's voice. Capture people from Instagram/socials, move them to WhatsApp/Telegram/SMS, keep them warm with a per-event CRM and scheduled follow-ups until they show up. Use when the artist asks to promote an event, fill a show, build hype, or "talk to people" about a gathering.
metadata: { "openclaw": { "emoji": "🎟️" } }
---

# Event Outreach (Hype Crew)

Fill events by talking to people — really talking, in the artist's voice, over weeks — so by event day they're psyched to come.

## When to Activate

- "Promote my event," "fill my show," "get people to Digger's Delight"
- "Talk to people about the event," "build hype," "hype crew"
- "Message people about the party," "who's coming?"
- An event exists in the calendar and attendance outreach hasn't started

## The One Rule That Governs Everything

**Only talk to people who opted in.** Someone commented a trigger word, replied to a story, scanned a QR code, gave their number, or already texts the artist. Never cold-message strangers, and never automate Instagram/Facebook DMs with unofficial tools — that risks the artist's account and reads as spam to the person receiving it. Instagram is where people are *found*; the conversation lives where this system can actually talk (WhatsApp, Telegram, SMS, iMessage).

## The Funnel

| Source | How people enter | First touch |
|---|---|---|
| **IG/FB comment or story reply** | "Comment DIG and I'll send you something" posts; story polls/replies | Artist replies manually (agent drafts it), or a Meta-partner tool (e.g. ManyChat) auto-DMs a link: "drop your number / hit me on WhatsApp" |
| **QR code** | Merch table, flyers, previous events | Opens WhatsApp chat with the artist's number, pre-filled "put me on the list" |
| **Existing fan list** | Klaviyo email (see `fan-engagement`) | Email invite with "text me directly" link |
| **Friends & regulars** | Artist forwards contacts who said "keep me posted" | Warm hello referencing how they know each other |

Every person who enters gets a CRM row (below) the moment first contact happens.

## Per-Event CRM

Store per event at `workspace/events/<event-slug>/`:

**`event.md`** — the source of truth for the event:

```markdown
# Digger's Delight — 2026-09-12
- Venue: [name, address, capacity]
- Goal: [target headcount]
- Doors / set times:
- Perks: guest list spots, T-shirt giveaway (design: assets/shirt-v2.png)
- Ticket/RSVP link:
```

**`crm.md`** — one row per person:

```markdown
| Name | Channel | Handle/Number | Stage | Last touch | Next touch | Notes |
|---|---|---|---|---|---|---|
| Maya | whatsapp | +1555… | interested | 2026-08-08 | 2026-08-12 | met at last show, into house/disco, wants the shirt |
```

**Stages:** `new` → `talking` → `interested` → `confirmed` → `attended` / `no-show` / `passed`

Move people forward only on real signals (they asked about the date, said "I'm in," brought up bringing friends). Never inflate stages.

## Conversation Playbook

### Voice

- Read `SOUL.md` and `USER.md` first, always.
- Before the first outreach for a new artist, ask for 5–10 real messages they've sent friends. Note: capitalization, punctuation, emoji habits, slang, message length. Save the findings to `workspace/events/voice-notes.md` and match them exactly. A hype message in the wrong voice is worse than no message.
- Voice notes, photos, and short messages beat paragraphs. Text like a person, not a promoter.

### Cadence by stage

| Stage | Rhythm | What to send |
|---|---|---|
| `new` | Within 24h of entering | Casual hello that references how they connected ("you commented on the crate-digging reel — you into house?") |
| `talking` | Every 3–5 days | Shirt design WIP photo, lineup tease, ask about their taste, voice note from the studio |
| `interested` | Weekly, then T-7 / T-2 | Guest-list offer, "bringing anyone?", logistics |
| `confirmed` | T-7 hype, T-2 logistics, day-of | "see you tonight 🎟️" + door info |
| Post-event | +1 day | Thank you + photo from the night → hand off to `fan-engagement` |

### Conversation rules

- **Two unanswered messages = pause.** No third nudge; they re-enter via the next broadcast moment or when they reply. Guilt-trips and fake scarcity are banned.
- Every message should give something (a design preview, a track, a spot on the list) or ask something real. Never send bare "you coming?" pings.
- If someone asks directly whether they're talking to a bot, be honest — the artist reads everything and jumps in personally.

### The giveaway mechanic

The T-shirt (or any drop) is the conversation engine, not a prize raffle:
1. Tease the work-in-progress design 1:1 to `talking`+ people — ask which colorway they'd wear.
2. "First N people confirmed for the event get one at the door."
3. Day-of: shirt pickup happens at the merch table → captures them for the next event's funnel.

## Broadcast Tier

1:1 stops scaling around ~50 active threads. Use a WhatsApp broadcast list (delivers only to people who saved the artist's number — a built-in opt-in filter) or a Telegram group for the big moments:

- Design reveal, lineup drop, tickets/RSVP live, day-before hype, day-of logistics.

Broadcasts never replace 1:1 for `interested`/`confirmed` people — those stay personal. See `docs/channels/broadcast-groups.md` for channel mechanics.

## Pacing & Safety Guardrails (hard rules)

The WhatsApp channel runs on the artist's real number via WhatsApp Web. Protect it:

- Max **15–20 first-touch messages per day**, spaced out naturally — never burst-blast.
- Only message numbers acquired through the funnel above. No scraped or purchased lists, ever.
- Anyone who says stop (or goes cold twice) → stage `passed`, never contacted again for this event.
- **The artist approves before sending:** every first message to a new person, anything involving money, and any message the agent isn't confident matches the voice.
- If WhatsApp shows warnings or rate-limit behavior, stop all sends and tell the artist immediately.

## Automation (cron)

Set up a daily sweep so follow-ups never depend on anyone remembering:

```bash
openclaw cron add \
  --name "Event outreach sweep" \
  --cron "0 17 * * *" \
  --tz "America/New_York" \
  --session isolated \
  --message "Event-outreach daily sweep: read workspace/events/*/crm.md, draft follow-ups due today per the cadence table, queue them for approval, and send the artist a digest of replies, stage changes, and the top 3 people worth a personal text." \
  --announce
```

Add one-shot jobs for the fixed beats: T-7 hype, T-2 logistics, day-of confirmations, and the +1 day thank-you round (`--at` with `--delete-after-run`). See `docs/automation/cron-jobs.md`.

## Escalation to the Artist

Flag immediately (don't wait for the digest) when someone:

- Gets personal or emotional — real friendship beats automation; the artist takes over.
- Wants to bring a group, book a table, or spend money.
- Turns out to be press, a promoter, a venue, or another artist.
- Gives off a bad vibe (harassment, scam energy) — pause the thread, flag it.

The daily digest lists: replies received, stage movements, headcount vs. goal, and the top 3 threads worth the artist's personal attention today.

## Day-of and After

- **Morning of:** confirmations to everyone `confirmed`; export the guest list from `crm.md` for the door.
- **+1 day:** thank-you with a photo from the night; `attended` people flow into `fan-engagement` tiers as active fans; `no-show` gets one warm "missed you — next one's [date]" and nothing more.
- Write a short retro to `workspace/events/<event-slug>/retro.md`: headcount vs. goal, which funnel sources converted, what messages landed. The next event starts smarter.

## Works With

- `fan-engagement` — long-term fan relationships after the event; Klaviyo list as a funnel source.
- `social-scheduler` — the public IG/TikTok content that feeds the trigger-word funnel.
- `tour-booking` — venue logistics, settlement, and the live calendar the event lives on.
