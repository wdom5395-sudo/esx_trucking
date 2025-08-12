ESX = exports["es_extended"]:getSharedObject()

function OpenDriverMenu()
    local elements = {}
    ESX.TriggerServerCallback('esx_trucker:getDrivers', function(drivers)
        for _, driver in ipairs(drivers) do
            table.insert(elements, {
                label = string.format("Driver #%d - Lvl %d | XP: %d/100 | $%d/hr", driver.id, driver.level, driver.experience, driver.incomeRate * Config.BasePay),
                value = driver.id
            })
        end

        ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'driver_menu', {
            title = 'Driver Management',
            align = 'top-left',
            elements = elements
        }, function(data, menu)
            -- Possible upgrades or firing logic here
        end, function(data, menu)
            menu.close()
        end)
    end)
end

RegisterCommand('drivermenu', function()
    OpenDriverMenu()
end, false)

-- Optional: Add driver management to your trucker hub menu here
