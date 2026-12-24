# NetBureau

*By Robinbrich*

Petite application Windows qui range le Bureau en dossiers : Jeux, Applications, Documents, Images, etc.

## Fonctions

- Aperçu des fichiers avant de les ranger
- Rangement en un clic, avec annulation du dernier rangement
- Thèmes violet, bleu et noir, en clair ou sombre
- Liste d’applications pour personnaliser Windows

## Utilisation

1. Téléchargez le projet (**Code** puis **Download ZIP**).
2. Extrayez le zip (**Extraire tout**).
3. Lancez `Lancer.bat`.

## À savoir

- NetBureau demande les droits administrateur pour déplacer les raccourcis du Bureau public. Ces raccourcis ne sont alors plus visibles sur les autres comptes du PC.
- `Lancer.bat` lance le script PowerShell en contournant la politique d’exécution, pour ce lancement uniquement. Lisez le code avant de l’exécuter.
- Les dossiers déjà présents sur le Bureau ne sont pas déplacés.
