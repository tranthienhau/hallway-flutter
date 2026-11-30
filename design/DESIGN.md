# Hallway Design System

Bright, energetic, friendly mobile social app for university students: what is happening on campus right now, and meeting in real life. Light theme. Bilingual: English screens are left-to-right; the Arabic screen mirrors to a full right-to-left layout (text right-aligned, back arrows point right, first tab on the right).

## Color (use ONLY these colors; no default violet or indigo, no flat neutral grey)
- Background: #F4FBFC (tinted near-white)
- Surface (cards, sheets): #FFFFFF; Surface alt (grouped rows, map buildings): #E6F4F7
- Accent (bright, large fills, icons, active states, big numerals): #00C2E8
- Accent fill (any button or chip with a WHITE label, links, chip text on tint): #00788F; pressed #007087
- Accent tint (selected states, chip fills, unread rows): #DBF6FC
- Support (decoration, event pins, notification dot, illustration accents): #FF7AB6; support strong (chart second series, icons): #FF529E
- Text primary #0C1C1F, secondary #3E5358, tertiary #5A6F74
- Hairline divider #D2E4E8; input and control borders #669CA0
- Status (text on tint): success #0E7C3A on #E3F4E9, warning #A75906 on #FAEFE1, danger #CE2020 on #FBE5E5, info #00748A on #E0EFF2
- Hero gradient (any surface carrying white text): #00788F -> #007087. The soft accent -> support blend (#00C2E8 -> #FF7AB6) is decoration only (thin borders, glows, badges), never behind text.

## Typography
- English UI and body: Barlow Condensed. Display (screen titles, hero numbers, app name): Oswald.
- Arabic text: IBM Plex Sans Arabic (Arabic-Indic digits allowed).
- Display 32 / 600 (screen titles, hero numbers)
- Title 20 / 600 (section headers, card titles)
- Body 16 / 400
- Label 14 / 600 (buttons, tabs, chips)
- Caption 13 / 500 (metadata, secondary color)
- Use only these 5 sizes. Minimum text 12px (13px chips and tags, 14px safety or legal text).

## Frame and layout
- 393x852 mobile frame. Keep top ~59px (status bar) and bottom ~34px (home indicator) clear of tappable content.
- 8pt spacing (4, 8, 12, 16, 24, 32), screen edge padding 20px, generous vertical rhythm.
- Radius: card 20, control 14, input 12, pill 999.
- Elevation: soft only, card = 0 1px 2px rgba(12,28,31,.04) + 0 8px 24px rgba(12,28,31,.06). No hard or black shadows.
- Icons: one set only, Lucide-style rounded outline, 24px, 1.75 stroke. Do not mix filled and outline.

## Controls (one spec each, reused on every screen)
- Primary button: pill, 52px tall, fill #00788F, white 14/600 label; pressed #007087; disabled 40% opacity.
- Secondary button: pill, white fill, 1.5px #669CA0 border, ink label.
- Text input: 12px radius, 52px tall, white, 1px #669CA0 border; focus = 2px #00788F ring; error = #CE2020 border + 13px helper.
- Card: white, 20px radius, soft shadow.
- Chip: pill, 32px tall, #DBF6FC fill, #00788F 13px label. Selected chip: #00788F fill, white label. Chips on a gradient use a dark translucent fill with white text, never white fill.
- Same button: pill, 36px tall, 1.5px #00788F outline, two-overlapping-circles icon + "Same 84"; pressed = #00788F fill, white label.
- Poll option: 44px row, 12px radius, #E6F4F7 track with a fill bar showing the percentage, label left and percentage right.

## Shared components
- Bottom tab bar (exactly 5 tabs) in this order: Pulse (activity icon), Plans (calendar icon), Map (map icon), Clubs (users icon), Passport (id-card icon). Arabic labels: النبض، الخطط، الخريطة، الأندية، الجواز (order mirrored in Arabic, Pulse rightmost). Flat white bar, 1px #D2E4E8 top border, no gradient. Active tab: icon + label in #00788F with a small #DBF6FC pill behind the icon. Inactive: #3E5358. Never rename, reorder, add or remove tabs.
- Header (tab screens): screen title in Display style on the left; on the right a bell icon button with a small #FF7AB6 dot and a round 36px real-photo avatar.

## Focal element
One bold focal element per screen (live poll card, featured hangout, QR ticket, passport card, shutter button, map sheet). Everything else stays quiet.

## Imagery
Real photography only for people, avatars, covers, onboarding and empty states: diverse university students in a modern Gulf campus setting, warm natural light. Stamps are flat 2D vector badges. Maps are flat 2D. NO 3D renders, claymorphism, isometric, CGI or glossy plastic objects.

## Meaning of color
Red only for errors, destructive actions and report/block. Warnings use the warning color with an icon.

## Privacy
The map shows places and plans only, never people or their location.

## Copy scope
Do not mention: live location, track friends, nearby people, dating, subscription, premium, crypto, ads. No invented integrations. People names only: Noor Haddad, Omar Saleh, Lina Farouk, Yusuf Rahman, Maya Chen, Khalid Mansour, Sara Idris, Adam Nasser. University name only: Coastline University.
