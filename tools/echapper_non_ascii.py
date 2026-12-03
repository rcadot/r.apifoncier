"""Échappe les caractères non ASCII des lignes de code R (hors commentaires).

R CMD check exige du code ASCII ; les commentaires et la documentation
roxygen peuvent rester accentués. Usage : python tools/echapper_non_ascii.py
"""

from pathlib import Path


def echapper(ligne: str) -> str:
    """Remplace chaque caractère non ASCII d'une ligne de code par son échappement unicode R."""
    if ligne.lstrip().startswith("#"):
        return ligne
    return "".join(c if ord(c) < 128 else chr(92) + f"u{ord(c):04x}" for c in ligne)


def main() -> None:
    """Traite tous les fichiers du dossier R/."""
    for fichier in sorted(Path("R").glob("*.R")):
        texte = fichier.read_text(encoding="utf-8")
        nouveau = "\n".join(echapper(l) for l in texte.split("\n"))
        if nouveau != texte:
            fichier.write_text(nouveau, encoding="utf-8", newline="\n")
            print(f"échappé : {fichier}")


if __name__ == "__main__":
    main()
