Config = {}

-- NPC Model
Config.NPCModel = 's_m_m_doctor_01'

-- Enable charging money for crutch removal
Config.ChargeMoney = true

-- Price to remove a crutch
Config.RemovalPrice = 250

-- Money account to charge ('cash' or 'bank')
Config.MoneyAccount = 'cash'

-- Animation settings
Config.Animation = {
    dict = 'mini@repair',
    anim = 'fixing_a_ped',
    duration = 3000
}

-- Notification settings
Config.Notifications = {
    success = 'Crutch removed successfully!',
    notEnoughMoney = 'You need $%s to remove the crutch!',
    noCrutch = 'You do not have a crutch.',
    cancelled = 'Crutch removal cancelled.',
    notAtLocation = 'You must be at a medical facility to remove crutches!'
}

-- Require player to be at a medical location to remove crutches
Config.RequireMedicLocation = false 

-- Medical locations where crutches can be removed
Config.MedicLocations = {
    {
        name = 'Pillbox Medical Center',
        coords = vector4(296.268127, -591.969238, 43.265259, 73.700790),
        radius = 50.0,
        blip = {
            enabled = true,
            sprite = 61,
            color = 2,
            scale = 0.8,
            label = 'Medical Center'
        }
    },
}
