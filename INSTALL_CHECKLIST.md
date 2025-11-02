# Helix-Core Installation Checklist

## ✅ Pre-Installation

- [ ] Download FiveM server artifacts
- [ ] Extract server files to dedicated folder
- [ ] Create `server.cfg` file
- [ ] Set up MySQL database (optional but recommended)

## ✅ Helix-Core Installation

- [ ] Copy `[helix]` folder to `resources/[helix]/`
- [ ] Verify all files are present:
  - [ ] `fxmanifest.lua`
  - [ ] `config.lua`
  - [ ] `server/main.lua`
  - [ ] `client/main.lua` & `client/hud.lua`
  - [ ] All `modules/*.lua` files
  - [ ] `nui/index.html`, `nui/style.css`, `nui/script.js`

## ✅ Configuration

- [ ] Edit `config.lua`:
  - [ ] Set `Config.UseMySQL = true` (if using database)
  - [ ] Configure Discord webhooks (optional)
  - [ ] Set admin identifiers in TX-Admin config
  - [ ] Adjust other settings as needed

- [ ] Configure `server.cfg`:
  - [ ] Add `ensure [helix]`
  - [ ] Add `ensure oxmysql` (if using database)
  - [ ] Add `ensure txAdmin` (optional)
  - [ ] Set MySQL connection string (if using database)

## ✅ Database Setup (if using MySQL)

- [ ] Create MySQL database
- [ ] Run `setup.sql` in database
- [ ] Verify connection string in `server.cfg`

## ✅ Dependencies

- [ ] Install required resources:
  - [ ] oxmysql (for database)
  - [ ] pma-voice (recommended for voice)
  - [ ] txAdmin (optional for admin panel)

## ✅ First Launch

- [ ] Start server with `./run.sh +exec server.cfg` (Linux) or `run.cmd +exec server.cfg` (Windows)
- [ ] Check console for Helix-Core initialization messages
- [ ] Verify no errors in server console
- [ ] Test basic functionality (join server, check HUD)

## ✅ Post-Launch Verification

- [ ] Join server as player
- [ ] Test HUD components (radial menu, notifications, etc.)
- [ ] Test admin commands (if admin)
- [ ] Check database for player data creation
- [ ] Verify Discord webhooks (if configured)

## 🎯 Quick Test Commands

Once server is running, test these in-game:

```
/helix:update:status    # Check update status
/helix:fivem:status     # Check FiveM version
/admin:heal             # Test admin commands (if admin)
/admin:announce Hello World success  # Test announcements
```

## 🔧 Troubleshooting

**Server won't start:**
- Check file paths in fxmanifest.lua
- Verify resource folder structure
- Check server.cfg syntax

**Helix-Core errors:**
- Check server console for specific error messages
- Verify config.lua syntax
- Ensure all dependencies are installed

**Database issues:**
- Verify MySQL server is running
- Check connection string format
- Run setup.sql manually

**HUD not working:**
- Check browser console (F8) for JavaScript errors
- Verify NUI files are loading
- Check client script initialization

## 📞 Support

If you encounter issues:
1. Check server console for error messages
2. Verify installation checklist above
3. Check file permissions (especially on Linux)
4. Ensure FiveM server is updated to latest recommended build
