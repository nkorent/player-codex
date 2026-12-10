local _, ns = ...

-- News (TASK-044; DR-003; PRD-ONB-REQ-028..030): what each release added, for the What's new
-- card. Pure: no WoW API, no global; the texts come from L when asked, in the client's locale.
--   News.RELEASES      the releases with news, oldest first: { version = "x.y.z", items = fn }
--                      where items() returns { { title, text }, ... } (L read at call time).
--                      Every release appends one entry here, with its locale keys (the release
--                      checklist's step; until 1.1.0 only a release that added a feature)
--   News.Current()     the last entry's version (nothing is read from the TOC)
--   News.Latest()      the current release's items
--   News.Since(seen, max)  the items of every release after seen, the newest release first, each
--                      release's items in order; seen nil or malformed (not "x.y.z" of whole
--                      numbers) gives every release's: never seen. With max (a number), whole
--                      releases only while their items total at most max, the newest release's
--                      always (1.1.1: every release has news, so an account that saw none would get
--                      a card taller than the screen). A new list of new tables
--   News.MAX_ITEMS     7: the most items the What's new card holds on a 768-high screen in every
--                      shipped locale and both pseudo-locales (layout_spec WN-widest)
--   News.Compare(a, b) -1, 0 or 1 comparing major, minor and patch as numbers; nil when a
--                      side is malformed
local News = {}
ns.News = News

local L = ns.L

News.RELEASES = {
  -- 1.0.0: M8 and M9 together (0.3.0 never shipped, so nobody has seen its news; TASK-043)
  { version = "1.0.0", items = function()
    return {
      { title = L["Group Finder"],
        text = L["Your ratings show next to names in the Group Finder; hover a name for your note. Right-click a group or an applicant and choose Codex Note."] },
      { title = L["Player lists"],
        text = L["Ratings now show in /who, Recent Allies and your guild's member list too. Hover a name to read your note."] },
      { title = L["A short tour"],
        text = L["New to Player Codex, or want a refresher? /charactercodex tour, or Show the tour in Options."] },
      { title = L["Ratings during PvP"],
        text = L["In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works."] },
      { title = L["Import from other addons"],
        text = L["iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes: Options > AddOns > Player Codex > Import from."] },
    }
  end },
  -- 1.1.0: the practice tour and the minimap button (TASK-047)
  { version = "1.1.0", items = function()
    return {
      { title = L["A clearer tour"],
        text = L["Step by step, with Back and Next. It opens each window for you. Show the tour below, or in Options."] },
      { title = L["Minimap button"],
        text = L["Click it for the settings, right-click it for all your notes. You can hide it in Options."] },
    }
  end },
  -- 1.1.1: the note window's buttons swapped, the Addon Compartment and button collectors (TASK-048);
  -- from 1.1.1 every release has an entry (the owner's call of 2026-12-06)
  { version = "1.1.1", items = function()
    return {
      { title = L["Save on the right"],
        text = L["In the note window, Save is now on the far right and Cancel left of it. Cancel closes without saving."] },
      { title = L["Addon list on the minimap"],
        text = L["Player Codex is also listed behind the small button with a number at the minimap's top right. Addons that gather minimap buttons now take its button too."] },
    }
  end },
  -- 1.1.2: closing a note with unsaved changes asks first (TASK-050)
  { version = "1.1.2", items = function()
    return {
      { title = L["No lost notes"],
        text = L["Closing a note with unsaved changes now asks first, so a misclick on Cancel loses nothing."] },
    }
  end },
  -- 1.2.0: the rate line when someone leaves your party (TASK-051)
  { version = "1.2.0", items = function()
    return {
      { title = L["Rate your group"],
        text = L["When someone leaves your party after 5 minutes, or you remove them, a line in chat asks if you want to rate them. Turn it off in Options."] },
    }
  end },
  -- 1.2.1: one player's [Rate] opens the note window; the card for several saves on Save (TASK-052)
  { version = "1.2.1", items = function()
    return {
      { title = L["Rate with Save"],
        text = L["[Rate] for one player opens the note window. For several, pick each rating, then click Save."] },
    }
  end },
  -- 1.3.0: share notes with the party or a player; imports ask before rating a player worse (TASK-053)
  { version = "1.3.0", items = function()
    return {
      { title = L["Share your notes"],
        text = L["In the list of notes, Share… sends the notes shown to your party or a player. They choose to take them; a player they rate better is theirs to decide."] },
      { title = L["Imports ask first"],
        text = L["When an import rates a player worse than you do, it asks you, one player at a time."] },
    }
  end },
  -- 1.3.1: the import preview lists the notes; no rate line for a player the codex has; one line for the
  -- party you leave (TASK-054)
  { version = "1.3.1", items = function()
    return {
      { title = L["See what comes in"],
        text = L["Before an import or a shared list saves anything, a window lists every note it brings, with Cancel and Import."] },
      { title = L["Quiet for rated players"],
        text = L["When a player you already have a note on leaves your party, no line in chat asks to rate them."] },
      { title = L["Rate the whole party"],
        text = L["When you leave a party, one line in chat asks to rate it, and [Rate] opens a card with everyone who was in it."] },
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

function News.Latest()
  return News.RELEASES[#News.RELEASES].items()
end

News.MAX_ITEMS = 7

function News.Since(seen, max)
  if parse(seen) == nil then seen = nil end
  local out = {}
  for i = #News.RELEASES, 1, -1 do
    local release = News.RELEASES[i]
    if seen == nil or News.Compare(release.version, seen) == 1 then
      local items = release.items()
      if max and #out > 0 and #out + #items > max then break end
      for _, item in ipairs(items) do out[#out + 1] = item end
    end
  end
  return out
end
