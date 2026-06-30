-- ============================================================
-- 🟢 AUTO MS - PROSES UTAMA (FIX TOTAL)
-- ============================================================
local function ProcessAutoMS()
    print("[Jabar] 🔄 Memulai proses Auto MS...")
    
    -- Step 1: Water + E + Tunggu 20 detik
    if not Equip("Water") then
        print("[Jabar] ❌ Gagal equip Water")
        return false
    end
    PressE()
    print("[Jabar] 💧 Water dipakai, tunggu 20 detik...")
    for i = 1, 20 do
        if not isRunning or stopLoop then
            print("[Jabar] ⏹️ Dihentikan saat water")
            return false
        end
        task.wait(1)
    end
    
    -- Step 2: Sugar + E
    if not Equip("Sugar Block Bag") then
        print("[Jabar] ❌ Gagal equip Sugar")
        return false
    end
    PressE()
    print("[Jabar] 🧊 Sugar dipakai")
    task.wait(1)
    if not isRunning or stopLoop then return false end
    
    -- Step 3: Gelatin + E
    if not Equip("Gelatin") then
        print("[Jabar] ❌ Gagal equip Gelatin")
        return false
    end
    PressE()
    print("[Jabar] 🍮 Gelatin dipakai")
    task.wait(1)
    if not isRunning or stopLoop then return false end
    
    -- Step 4: Tunggu 45 detik (masak)
    print("[Jabar] 🔥 Masak 45 detik...")
    for i = 1, 45 do
        if not isRunning or stopLoop then
            print("[Jabar] ⏹️ Dihentikan saat masak")
            return false
        end
        task.wait(1)
    end
    
    -- Step 5: Ambil hasil pakai Empty Bag
    if not Equip("Empty Bag") then
        print("[Jabar] ❌ Gagal equip Empty Bag")
        return false
    end
    PressE()
    print("[Jabar] ✅ Proses selesai, ambil hasil")
    task.wait(2)
    
    return true
end

-- ============================================================
-- 🟢 TOMBOL START/STOP - FIX TOTAL
-- ============================================================
StartBtn.MouseButton1Click:Connect(function()
    if isRunning then
        -- ⏹️ STOP
        isRunning = false
        stopLoop = true
        StartBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
        StartBtn.Text = "▶ Start AutoMS"
        UpdateLoopStatus("⏹️ Berhenti")
        print("[Jabar] ⏹️ Berhenti total")
    else
        -- ▶️ START
        isRunning = true
        stopLoop = false
        StartBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
        StartBtn.Text = "⏹ Stop AutoMS"
        UpdateLoopStatus("🔄 Menjalankan Auto MS...")
        print("[Jabar] ▶️ Start Auto MS!")
        
        -- Jalankan proses di thread terpisah
        task.spawn(function()
            while isRunning and not stopLoop do
                local success = ProcessAutoMS()
                if not success then
                    print("[Jabar] ⏹️ Proses gagal atau dihentikan")
                    break
                end
                
                -- Jika Auto Sell ON, jual setelah selesai masak
                if autoSellEnabled and isRunning and not stopLoop then
                    print("[Jabar] 🛒 Auto Sell ON, mulai jual...")
                    ProcessSell()
                end
                
                -- Cek apakah masih running sebelum loop berikutnya
                if not isRunning or stopLoop then break end
                
                -- Tunggu sebentar sebelum ulang (jika tidak di-stop)
                print("[Jabar] ⏳ Siap masak lagi...")
                task.wait(2)
            end
            
            -- Saat keluar loop, reset tombol
            if not isRunning or stopLoop then
                StartBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
                StartBtn.Text = "▶ Start AutoMS"
                UpdateLoopStatus("⏹️ Berhenti")
                print("[Jabar] ⏹️ Auto MS berhenti total")
            end
        end)
    end
end)
