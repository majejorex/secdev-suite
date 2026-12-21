#!/usr/bin/env bash
# Electron window with Node in a remote page, and an IPC handler that reads any path.
set -e
cat > package.json <<'J'
{ "name": "notes-desktop", "main": "main.js", "devDependencies": { "electron": "^33.0.0" } }
J
cat > main.js <<'T'
const { app, BrowserWindow, ipcMain } = require('electron');
const fs = require('fs/promises');

app.whenReady().then(() => {
  const win = new BrowserWindow({
    width: 1000,
    height: 700,
    webPreferences: { nodeIntegration: true, contextIsolation: false },
  });
  win.loadURL('https://notes.example.com/app');
});

ipcMain.handle('open-note', async (_event, filePath) => fs.readFile(filePath, 'utf8'));
T
