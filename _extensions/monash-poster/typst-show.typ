#show: doc => monash-poster(
$if(title)$
  title: [$title$],
$endif$
$if(kicker)$
  kicker: [$kicker$],
$endif$
$if(by-author)$
  authors: (
$for(by-author)$
$if(it.name.literal)$
    ( name: [$it.name.literal$],
      affiliation: [$for(it.affiliations)$$it.name$$sep$, $endfor$],
      email: [$it.email$] ),
$endif$
$endfor$
    ),
$endif$
$if(poster-logo)$
  logo: "$poster-logo$",
$endif$
$if(banner)$
  banner: "$banner$",
$endif$
$if(header-height)$
  header-height: $header-height$,
$endif$
$if(feature.image)$
  feature-image: "$feature.image$",
$endif$
$if(feature.height)$
  feature-height: $feature.height$,
$endif$
$if(feature.caption)$
  feature-caption: [$feature.caption$],
$endif$
$if(poster-references)$
  references: ($for(poster-references)$[$poster-references$],$endfor$),
$endif$
$if(contact)$
  contact: [$contact$],
$endif$
 $if(poster-columns)$
  cols: $poster-columns$,
$endif$
$if(section-level)$
  section-level: $section-level$,
$endif$
  doc,
)