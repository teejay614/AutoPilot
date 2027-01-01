-- //ap posts: one command for everything AutoPilot says in party chat by itself: asking for the buffs you go without, for Dispel, Erase and Stun,
-- your ailments, what you stunned, and calling your party in for Accession.
-- Off holds all of it back, on every job and character, and leaves your choices alone. On switches them all on.
local callout = require('lib/callout')
local posts = {}

function posts.off(settings) return settings.auto_posts == false end

-- What to add to an answer when you switch one of them on while all are held back.
function posts.note(settings) return posts.off(settings) and '. But all party posts are off: //ap posts on' or '' end

-- word = on, off or nil. profile: the one in use, or nil. save() and save_profile() keep the changes. Returns what to say.
function posts.command(word, settings, profile, save, save_profile)
    if word == 'off' then
        settings.auto_posts = false
        save()
        return 'All automatic party posts OFF. //ap posts on turns them all on'
    elseif word == 'on' then
        settings.auto_posts, settings.callout = true, true
        callout.all(settings)
        save()
        if profile then profile.magic.buffs.ask = true save_profile() end
        return 'All automatic party posts ON: ailments, Erase, Dispel, Stun on your list' .. (profile and ', and asking for buffs on this job' or '')
    elseif word then return 'Use //ap posts on or off' end
    if posts.off(settings) then return 'All automatic party posts are OFF. //ap posts on turns them all on' end
    return ('Party posts: ailments, Dispel and Stun %s, asking for buffs on this job %s. //ap posts off stops them all'):format(
        settings.callout and 'ON' or 'OFF', profile and profile.magic.buffs.ask and 'ON' or 'OFF')
end

return posts
