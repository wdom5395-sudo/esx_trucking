ESX = exports["es_extended"]:getSharedObject()

local driversData = {}

-- Load drivers from DB
MySQL.ready(function()
    local result = MySQL.Sync.fetchAll("SELECT * FROM trucker_drivers", {})
    for _, row in ipairs(result) do
        if not driversData[row.owner] then
            driversData[row.owner] = {}
        end
        table.insert(driversData[row.owner], {
            id = row.id,
            level = row.level,
            experience = row.experience,
            incomeRate = row.incomeRate
        })
    end
end)

-- Save drivers to DB
function saveDrivers(identifier)
    if not driversData[identifier] then return end
    for _, driver in ipairs(driversData[identifier]) do
        MySQL.Async.execute(
            "UPDATE trucker_drivers SET level = @level, experience = @exp, incomeRate = @rate WHERE id = @id",
            {
                ['@level'] = driver.level,
                ['@exp'] = driver.experience,
                ['@rate'] = driver.incomeRate,
                ['@id'] = driver.id
            }
        )
    end
end

-- Get drivers for a player
ESX.RegisterServerCallback('esx_trucker:getDrivers', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    cb(driversData[xPlayer.identifier] or {})
end)

-- Passive income loop
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(Config.PassiveIncomeInterval * 60 * 1000)
        for identifier, drivers in pairs(driversData) do
            local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
            if xPlayer then
                local totalIncome = 0
                for _, driver in ipairs(drivers) do
                    local income = driver.incomeRate * driver.level * Config.BasePay
                    totalIncome = totalIncome + income

                    local oldLevel = driver.level
                    driver.experience = driver.experience + Config.XPGainPerCycle
                    if driver.experience >= Config.XPRequired then
                        driver.experience = driver.experience - Config.XPRequired
                        driver.level = math.min(driver.level + 1, Config.MaxDriverLevel)
                    end

                    if driver.level > oldLevel then
                        TriggerClientEvent('esx:showNotification', xPlayer.source,
                            ('Your driver #%d leveled up to level %d!'):format(driver.id, driver.level))
                    end
                end

                if totalIncome > 0 then
                    xPlayer.addMoney(totalIncome)
                    TriggerClientEvent('esx:showNotification', xPlayer.source,
                        ('Your drivers earned $%d in passive income.'):format(totalIncome))
                    saveDrivers(identifier)
                end
            end
        end
    end
end)
