# INF Pings v1.1.0

Standalone FiveM alert system using inf_lib notifications and native GTA V map blips.

## Installation
1. Copy the `inf_pings` folder into your resources directory.
2. Start `inf_lib` before `inf_pings` in server.cfg:
   ```cfg
   ensure inf_lib
   ensure inf_pings
   ```
3. Set up ACE permissions in server.cfg **before** the resource is started:
   ```cfg
   # Example: assign permissions to existing admin and police groups.
   add_ace group.admin inf_pings.admin allow
   add_ace group.admin inf_pings.transport allow
   add_ace group.police inf_pings.transport allow
   ```
   `group.police` is only an example ACE group; it is **not** automatically linked to Qbox police jobs. Configure your server's ACE principals or bridge your job system to ACE. Admins can be assigned transport permission too.

## Commands
- `/pdrestock`: Start/stop armory restock alert (admin ACE only).
- `/pddisposal`: Start/stop evidence disposal alert (admin ACE only).
- `/pdtransport John Doe`: Start prisoner transport alert with prisoner name (transport ACE only).
- `/pdtransport`: Stop your current prisoner transport alert.

Only one alert can be active per player. Alerts notify the entire server immediately, then every five minutes, with last known street, area, vehicle and color. Prisoner transport also shows the entered prisoner name. Alerts end automatically after one hour or on disconnect. Repeating the same command stops the alert early.

The server manages session timing and uses server-side player coordinates. Vehicle names/colors and street/area labels are gathered from GTA natives on the activating player's client.

## Configuration
Edit `config.lua` to adjust the update interval, duration, blip appearance, and ACE permission names. Requires `inf_lib` providing `@inf_lib/init.lua` and `lib.notify`.
