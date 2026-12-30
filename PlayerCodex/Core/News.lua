local _, ns = ...

-- News (TASK-044; DR-003; PRD-ONB-REQ-028..030): what each release added, for the What's new
-- card. Pure: no WoW API, no global; the texts come from L when asked, in the client's locale.
--   News.RELEASES      the releases with news, oldest first: { version = "x.y.z", items = fn,
--                      recap = "x.y.z" or nil } where items() returns { { title, text }, ... } (L
--                      read at call time). Every release appends one entry here, with its locale
--                      keys (the release checklist's step; until 1.1.0 only a release that added a
--                      feature). A recap (1.3.2, TASK-055) shows the releases after it again
--                      while this release is listed: 1.3.2 re-explains 1.3.1 and 1.3.0
--   News.Current()     the last entry's version (nothing is read from the TOC)
--   News.Latest()      the news after the release before the last (all of it with one release):
--                      the current release's items, and its recap's
--   News.Since(seen)   the items of every release after seen, the newest release first, each
--                      release's items in order, each item { title, text, version } with its
--                      release's version; seen nil or malformed (not "x.y.z" of whole numbers)
--                      gives every release's: never seen. A listed release's well-formed recap
--                      older than the floor lowers the floor to it, so its releases come again,
--                      once. No cap: the What's new card scrolls (1.3.2; from 1.1.1 to 1.3.1 the
--                      login's card held seven items). A new list of new tables
--   News.Compare(a, b) -1, 0 or 1 comparing major, minor and patch as numbers; nil when a
--                      side is malformed
local News = {}
ns.News = News

local L = ns.L

News.RELEASES = {
  -- 1.0.0: M8 and M9 together (0.3.0 never shipped, so nobody has seen its news; TASK-043)
  { version = "1.0.0", items = function()
    return {
      { title = L["Your ratings in the Group Finder"],
        text = L["When you look for a group, or players sign up to yours, your rating now shows next to the names of players you have a note on. Hover a name to read your note. To write a note, right-click a group or an applicant and choose Codex Note."] },
      { title = L["Your ratings in player lists"],
        text = L["Your ratings now also show in the /who list, in Recent Allies and in your guild's member list. Hover a name in any of them to read your note about that player."] },
      { title = L["A short tour of Player Codex"],
        text = L["New to Player Codex, or want a refresher? The tour shows you around in a few steps. Start it any time by typing /playercodex tour, or with Show the tour in the Player Codex settings."] },
      { title = L["Ratings pause during PvP"],
        text = L["In PvP matches, and whenever Blizzard restricts addons, ratings in chat and in player lists pause. They come back as soon as it ends. Your notes are never lost, and Codex Note keeps working the whole time."] },
      { title = L["Bring your notes from other addons"],
        text = L["Used iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes before? You can copy their notes into Player Codex. Go to Options > AddOns > Player Codex and pick the addon under Import from."] },
    }
  end },
  -- 1.1.0: the practice tour and the minimap button (TASK-047; its clicks as they are from 1.3.3, TASK-056)
  { version = "1.1.0", items = function()
    return {
      { title = L["A clearer, step-by-step tour"],
        text = L["The tour now walks you through Player Codex one step at a time, with Back and Next buttons. It opens each window for you, so you can see everything without another player around. Start it with Show the tour below, or from the settings."] },
      { title = L["A minimap button"],
        text = L["A Player Codex button now sits on the edge of your minimap. Click it to see all your notes, or right-click it for a menu with the settings and more. You can drag it around the minimap, or hide it in the settings."] },
    }
  end },
  -- 1.1.1: the note window's buttons swapped, the Addon Compartment and button collectors (TASK-048);
  -- from 1.1.1 every release has an entry (the owner's call of 2026-12-06)
  { version = "1.1.1", items = function()
    return {
      { title = L["Save is now on the right"],
        text = L["In the note window, Save is now the button on the far right, with Cancel to its left. Cancel closes the window without saving anything."] },
      { title = L["Player Codex in the addon menu"],
        text = L["Player Codex now also appears in the game's addon menu, behind the small button with a number at the top right of your minimap. If an addon of yours gathers minimap buttons into one bar, the Player Codex button now joins that bar too."] },
    }
  end },
  -- 1.1.2: closing a note with unsaved changes asks first (TASK-050)
  { version = "1.1.2", items = function()
    return {
      { title = L["No more lost notes"],
        text = L["If you close a note with changes you haven't saved, Player Codex now asks first. Choose Discard to close without saving, or Keep editing to go back to your note. A click on Cancel by mistake no longer loses what you wrote."] },
    }
  end },
  -- 1.2.0: the rate line when someone leaves your party (TASK-051)
  { version = "1.2.0", items = function()
    return {
      { title = L["Rate the players you grouped with"],
        text = L["When someone leaves your party after you've played together for 5 minutes, or you remove them, Player Codex asks in chat if you want to rate them. Click [Rate] in that message to give them a rating. Nothing pops up on its own, and you can turn this off in the settings."] },
    }
  end },
  -- 1.2.1: one player's [Rate] opens the note window; the card for several saves on Save (TASK-052)
  { version = "1.2.1", items = function()
    return {
      { title = L["Rating made simpler"],
        text = L["Clicking [Rate] for one player now opens the note window, where you pick a rating and can write a note. When several players left, a window lists all of them: pick a rating for each, then click Save."] },
    }
  end },
  -- 1.3.0: share notes with the party or a player; imports ask before rating a player worse (TASK-053)
  { version = "1.3.0", items = function()
    return {
      { title = L["Share your notes with other players"],
        text = L["Open the list of your notes and click Share… to send the notes it shows to your party or to one player. They get an offer and decide whether to take your notes. If you rate a player worse than they do, they are asked which rating to keep."] },
      { title = L["Imports ask before changing a rating"],
        text = L["When an import would give a player a worse rating than yours, Player Codex now asks you first, one player at a time. You decide whether to keep your rating or take the new one. If the import rates a player the same as you or better, your note stays as it is."] },
    }
  end },
  -- 1.3.1: the import preview lists the notes; no rate line for a player the codex has; one line for the
  -- party you leave (TASK-054)
  { version = "1.3.1", items = function()
    return {
      { title = L["Check notes before you import them"],
        text = L["When you import notes from another addon, or someone shares their notes with you, Player Codex now shows you a list first: every player, their rating and the start of their note. Look it over, then click Import to save them, or Cancel if you don't want them. Nothing is saved until you click Import."] },
      { title = L["No questions about players you already rated"],
        text = L["When someone leaves your party, Player Codex asks in chat if you want to rate them. It now skips players you already have a note on, so you only get asked about people who are new to you."] },
      { title = L["Rate your whole party at once"],
        text = L["When you leave a party, you now get one message in chat instead of one per player. Click [Rate] in it and a window opens with everyone from that party. Pick a rating for each player and click Save. Players you rated before show their current rating, so you can change it."] },
    }
  end },
  -- 1.3.2: the clearer update notes (TASK-055; the owner, 2026-12-13: the notes were "jako kratki i
  -- nerazumni"); its recap shows 1.3.1 and 1.3.0 again, in their new words
  { version = "1.3.2", recap = "1.2.1", items = function()
    return {
      { title = L["Clearer update notes"],
        text = L["This window now explains each change in full: what is new, where to find it and how it helps you. Below you'll find the last two updates again, explained in more detail."] },
    }
  end },
  -- 1.3.3: a click on the minimap button opens the list of notes, a right-click the Player Codex menu
  -- (TASK-056; the owner, 2026-12-13: "lijevi klik mora otvorit codex popis. a desni izbornik").
  { version = "1.3.3", items = function()
    return {
      { title = L["One-click notes and a right-click menu"],
        text = L["Clicking the Player Codex button on your minimap now opens the list of all your notes. Right-click it for a small menu where you can open the settings, start the tour, see what's new or hide the button. Player Codex in the game's addon menu, at the top right of your minimap, works the same way, so you can bring the button back from there."] },
    }
  end },
  -- 1.4.0: a note by typing a name, checked with /who (TASK-057)
  { version = "1.4.0", items = function()
    return {
      { title = L["Add a note by typing a name"],
        text = L["Click Add note… in your list of notes and type a character's name. Player Codex checks the name with /who and fills in their class, race, level and guild. If they are not online, you can still save the note."] },
    }
  end },
  -- 1.5.0: guild sync, the list's tabs, the command's new name, guild notes in the note window, Report a bug,
  -- [Rate] for one player (TASK-058)
  { version = "1.5.0", items = function()
    return {
      { title = L["Share notes with your guild automatically"],
        text = L["Turn on Guild sync in the settings, then tick Share with guild on a note. Guildmates who use Player Codex see it beside their own notes, and you see theirs. It keeps itself up to date: nobody has to send anything."] },
      { title = L["Guild notes, their history, and Ignore"],
        text = L["Your list of notes now has tabs: My notes, Guild notes and Received. Click a player in Guild notes to see every change, who wrote it and who brought it to you. If something looks wrong, ignore that change or that guildmate, and undo it later in the settings."] },
      { title = L["The command is now /playercodex"],
        text = L["Type /playercodex to open your notes. The old /charactercodex still works."] },
      -- the owner, 2026-12-28: guild notes in the note window, Report a bug, [Rate] for one player
      { title = L["Guild notes in the note window"],
        text = L["When your guildmates wrote about a player, the note window now has two tabs: My note and Guild notes. Guild notes shows each of their notes in full, and History… shows every change."] },
      { title = L["Report a bug in one click"],
        text = L["Something not working? Click Report a bug… in the settings or in the minimap button's menu. The report is already selected: copy it with Ctrl+C and post it on Player Codex's CurseForge page."] },
      { title = L["[Rate] always opens the rating window"],
        text = L["Clicking [Rate] in chat now always opens the window with the players to rate, also when there is only one. Player Codex also remembers your last 20 parties, so an older [Rate] still works."] },
    }
  end },
  -- 1.5.1: guild notes about the player's own characters (TASK-059; the owner, 2026-12-29)
  { version = "1.5.1", items = function()
    return {
      { title = L["Guild notes about your own characters"],
        text = L["Player Codex now asks the game which members of your guild are your own characters. A guildmate's note about one of them is no longer kept on your other characters, and one kept before is removed."] },
    }
  end },
  -- 1.5.2: a kick in the open world counts after 5 minutes; Unknown names (TASK-060; the owner, 2026-12-30)
  { version = "1.5.2", items = function()
    return {
      { title = L["No rating request after a layer swap"],
        text = L["When you remove a player from your party in the open world, for example after a layer swap, Player Codex now asks you to rate them only if they were in your party for 5 minutes. In a dungeon, removing a player still asks at once. Players still in your party are also no longer taken for gone when the game briefly cannot show their names."] },
    }
  end },
}

-- The three numbers of a well-formed version, or nil.
local function parse(v)
  if type(v) ~= "string" then return nil end
  local major, minor, patch = v:match("^(%d+)%.(%d+)%.(%d+)$")
  if not major then return nil end
  return { tonumber(major), tonumber(minor), tonumber(patch) }
end

function News.Compare(a, b)
  local x, y = parse(a), parse(b)
  if not (x and y) then return nil end
  for i = 1, 3 do
    if x[i] ~= y[i] then return x[i] < y[i] and -1 or 1 end
  end
  return 0
end

function News.Current()
  return News.RELEASES[#News.RELEASES].version
end

function News.Since(seen)
  local floor = parse(seen) and seen or nil
  local out = {}
  for i = #News.RELEASES, 1, -1 do
    local release = News.RELEASES[i]
    if floor == nil or News.Compare(release.version, floor) == 1 then
      for _, item in ipairs(release.items()) do
        out[#out + 1] = { title = item.title, text = item.text, version = release.version }
      end
      if floor ~= nil and News.Compare(floor, release.recap) == 1 then floor = release.recap end
    end
  end
  return out
end

function News.Latest()
  local before = News.RELEASES[#News.RELEASES - 1]
  return News.Since(before and before.version)
end
