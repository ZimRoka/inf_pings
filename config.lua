Config = {}

-- Assign these ACE permissions in server.cfg (see README).
Config.AdminAce = 'inf_pings.admin'
Config.TransportAce = 'inf_pings.transport'

Config.UpdateSeconds = 5 * 60
Config.DurationSeconds = 60 * 60
Config.BlipScale = 0.95
Config.BlipFlash = true

-- GTA V blip sprite IDs; replace these if your server uses other sprites.
Config.Alerts = {
    pdrestock = {
        title = 'PD Armory Restock',
        sprite = 50, -- supply / package-style marker
        color = 3, -- light blue
    },
    pddisposal = {
        title = 'PD Evidence Disposal',
        sprite = 478, -- shield-style marker
        color = 17, -- orange
    },
    pdtransport = {
        title = 'PD Prisoner Transport',
        sprite = 56, -- police-style marker
        color = 1, -- red
    }
}
