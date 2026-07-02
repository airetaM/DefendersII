-- Music playback manager with track rotation

local MusicManager = {}

MusicManager.Tracks = { "track1", "track2", "track3" }
MusicManager.LastTrack = nil
MusicManager.SecondLastTrack = nil
MusicManager.CurrentPlayTime = 0

function MusicManager.GetPlayTime(track)
    if track == "track1" or track == "track2" then
        return 300
    else
        return 218
    end
end

function MusicManager.PlayRandomTrack()
    local track = Utils.Random(MusicManager.Tracks)
    if track == MusicManager.LastTrack or track == MusicManager.SecondLastTrack then
        return MusicManager.PlayRandomTrack()
    end
    MusicManager.SecondLastTrack = MusicManager.LastTrack
    MusicManager.LastTrack = track
    Media.PlayMusic(track)
    return track
end

function MusicManager.Start()
    local track = MusicManager.PlayRandomTrack()
    local playTime = MusicManager.GetPlayTime(track)
    Trigger.AfterDelay(DateTime.Seconds(playTime), function()
        MusicManager.Start()
    end)
end

return MusicManager
