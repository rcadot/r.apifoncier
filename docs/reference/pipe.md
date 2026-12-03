# Opérateur pipe

Réexporté depuis magrittr pour compatibilité avec la version 0.4. Le
pipe natif `|>` (R \>= 4.1) le remplace avantageusement.

## Utilisation

``` r
lhs %>% rhs
```

## Arguments

- lhs:

  Valeur ou résultat d'un appel.

- rhs:

  Appel de fonction utilisant `lhs`.

## Valeur de retour

Le résultat de `rhs(lhs)`.
