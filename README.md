# MX Drive Modes 🚗💨

![MX Project Banner](https://cdn.discordapp.com/attachments/1474805838240809052/1475835675407286415/image.png?ex=699eee94&is=699d9d14&hm=91cdb67f744c8fe1ff217f4b57902b8334969693ebfdc25e38129cc542dd7271&)

**MX Drive Modes** is a lightweight, high-performance vehicle management script for FiveM. It allows players to toggle between **Eco**, **Sport**, and **No TCS** modes, dynamically altering vehicle handling, RPM behavior, and fuel consumption in real-time.

---

## 📢 Support & Custom Scripts
Looking for help, script updates, or a completely custom script for your server? 
**Join the community here:**
👉 [**Join our Discord Server**](https://discord.gg/HSjEWAtCwE)

---

## ✨ Features

* **Three Distinct Modes**:
    * 🌿 **Eco Mode**: Reduced horsepower, smoother acceleration, and optimized fuel economy.
    * 🏁 **Sport Mode**: Increased horsepower, higher RPM shifting, and aggressive torque.
    * 🏎️ **No TCS**: Maximum power with Traction Control disabled—perfect for drifting.
* **Dual Fuel Support**: Automatically detects and works with both `LegacyFuel` and `nd-fuel`.
* **Dynamic Fuel Scaling**: Fuel consumption is calculated based on RPM and Speed.
* **Weather Awareness**: High-performance modes (Sport/No TCS) suffer from reduced traction during rain.
* **Built-in UI**: Clean, color-coded text display positioned perfectly above the minimap.

---

## ⌨️ Controls (Default)

| Key | Mode | Effect |
| :--- | :--- | :--- |
| **1** | **Eco** | High efficiency, low acceleration, Green UI. |
| **2** | **Sport** | High RPM, increased top speed, Red UI. |
| **3** | **No TCS** | Drift handling, maximum torque, Orange UI. |

---

## 🛠️ Installation

1. Download the repository.
2. Create a folder named `mx-drivemodes` in your server's `resources` directory.
3. Place the `fxmanifest.lua` and `client.lua` inside that folder.
4. Add the following to your `server.cfg`:
   ```lua
   ensure mx-drivemodes