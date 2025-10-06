Solo App 3 – Pokemon API App

API Used: PokeAPI
Example endpoint:
https://pokeapi.co/api/v2/pokemon/pikachu

How to Run:
	1.	flutter pub get
	2.	flutter run -d iOS

User Action:
	•	Users can search Pokémon by name or ID (ex. “25” or “pikachu”).
	•	They can also tap the refresh icon to reload the list.

Edge Case:
If a user searches for a non-existent Pokémon (e.g. abcde), the app shows a clear error message (“No Pokémon found”) with a Retry button — no crashes occur.