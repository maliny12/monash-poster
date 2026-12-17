#show: doc => poster(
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
      affiliations: ($for(it.affiliations)$[$it.name$],$endfor$),
    ),
$endif$
$endfor$
    ),
$endif$
$if(poster-logo)$
  logo: "$poster-logo$",
$endif$
$if(title-size)$
  title-size: $title-size$,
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
  contact: (
$for(contact)$
$if(it.text)$
    (icon: "$it.icon$", text: [$it.text$]),
$else$
    (icon: "mail", text: [$it$]),
$endif$
$endfor$
  ),
$endif$
 $if(poster-columns)$
  cols: $poster-columns$,
$endif$
$if(card-gap)$
  card-gap: $card-gap$,
$endif$
$if(card-radius)$
  card-radius: $card-radius$,
$endif$
$if(poster-font-size)$
  font-size: $poster-font-size$,
$endif$
$if(section-level)$
  section-level: $section-level$,
$endif$
  doc,
)