## Core Endpoint Migration Map

The following table maps the 2018-era endpoints to the current V4/V5 standards.

| Feature | Old Endpoint (2018/V3) | Current Endpoint (2026/V5) | Key Change |
| --- | --- | --- | --- |
| **Player Lookup** | `/lol/summoner/v3/summoners/by-name/{name}` | `/riot/account/v1/accounts/by-riot-id/{gameName}/{tagLine}` | **CRITICAL:** Summoner Names are removed. You must now use `gameName` + `tagLine` (Riot ID) to get a `puuid`. |
| **Summoner Details** | `/lol/summoner/v3/summoners/{summonerId}` | `/lol/summoner/v4/summoners/by-puuid/{puuid}` | Use `puuid` obtained from Account-V1 instead of `summonerId`. |
| **Match Lists** | `/lol/match/v3/matchlists/by-account/{accountId}` | `/lol/match/v5/matches/by-puuid/{puuid}/ids` | Now returns a list of Match IDs directly. Uses **Regional** routing (e.g., `americas`) instead of Platform (e.g., `na1`). |
| **Match Details** | `/lol/match/v3/matches/{matchId}` | `/lol/match/v5/matches/{matchId}` | Schema completely overhauled. Timeline data is often separate. |
| **Leagues/Rank** | `/lol/league/v3/positions/by-summoner/{id}` | `/lol/league/v4/entries/by-summoner/{encryptedSummonerId}` | Requires `encryptedSummonerId` (from Summoner-V4). |

## 1\. Player Lookup & Authentication Update

**Old Flow:** User enters "Doublelift" -> API gets Summoner Data directly.  
**New Flow:** User enters "Doublelift#NA1" -> API gets Account Data (PUUID) -> API gets Summoner Data.

You must update your controller (likely `summoners_controller.rb`) to handle the **Account-V1** lookup first.

**Step 1: Get PUUID by Riot ID**

-   **Endpoint:** `GET https://americas.api.riotgames.com/riot/account/v1/accounts/by-riot-id/{gameName}/{tagLine}`
    
-   **Input:** `Doublelift` (gameName), `NA1` (tagLine)
    
-   **Output Schema:**
    
    json
    
    `{   "puuid": "78-char-string...",  "gameName": "Doublelift",  "tagLine": "NA1" }`
    
    _Use this `puuid` for all subsequent calls._[developer.riotgames+1](https://developer.riotgames.com/apis)
    

**Step 2: Get Summoner Details (Optional but recommended)**  
If you need the "Summoner Level" or "Profile Icon":

-   **Endpoint:** `GET https://na1.api.riotgames.com/lol/summoner/v4/summoners/by-puuid/{puuid}`
    
-   **Note:** This returns the `id` (encryptedSummonerId) needed for League/Ranked endpoints.[support-developer.riotgames+1](https://support-developer.riotgames.com/hc/en-us/articles/22698698001939-League-of-Legends)
    

## 2\. Match History (Match-V5) Update

The match system has moved from "Platform Routing" (NA1, EUW1) to "Regional Routing" (Americas, Europe, Asia).

**Step 1: Fetch Match IDs**

-   **Old:** `/lol/match/v3/matchlists/by-account/...` returned a complex object with indexes.
    
-   **New:** `GET https://americas.api.riotgames.com/lol/match/v5/matches/by-puuid/{puuid}/ids`
    
-   **Output:** Simple array of strings: `["NA1_1234567890", "NA1_1234567891", ...]`.[riot-watcher.readthedocs+1](https://riot-watcher.readthedocs.io/en/latest/riotwatcher/LeagueOfLegends/MatchApiV5.html)
    

**Step 2: Fetch Match Details**

-   **Endpoint:** `GET https://americas.api.riotgames.com/lol/match/v5/matches/{matchId}`
    
-   **Schema Changes:**
    
    -   **Metadata:** Now contains `matchId`, `participants` (list of PUUIDs).
        
    -   **Info:** The `participantIdentities` field is **gone**. Player info is now directly inside the `participants` array objects.
        
    -   **Stats:** Field names have changed (e.g., `cs` might be `totalMinionsKilled`).
        

## 3\. League & Ranked Stats

-   **Endpoint:** `/lol/league/v4/entries/by-summoner/{encryptedSummonerId}`
    
-   **Input:** Requires the `id` from the Summoner-V4 endpoint (Step 1.2 above), _not_ the `puuid`.[stackoverflow](https://stackoverflow.com/questions/73323733/get-data-from-riot-api-noob-version)​
    
-   **Schema:** largely similar to V3, returning an array of queue entries (Solo/Duo, Flex).
    

## Summary Checklist for Your Code

1.  **Search** for `by-name` in your controllers and **replace** with the `Account-V1` (Riot ID) logic.
    
2.  **Search** for `match/v3` or `match/v4` and **replace** with `match/v5`.
    
3.  **Update Routing:** Ensure Match-V5 calls use regional URLs (`americas.api...`) while Summoner/League calls use platform URLs (`na1.api...`).
    
4.  **Database Migration:** If you store user data, add a column for `puuid` (78 chars) and `riot_id` (`gameName` + `#` + `tagLine`). The old `accountId` is no longer sufficient.



