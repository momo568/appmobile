/// Coordonnées GPS sous forme de record Dart (Dart 3).
///
/// Un record est une petite valeur immuable, sans classe à écrire :
/// `final LatLon p = (lat: 35.2403, lon: 9.1197);` puis `p.lat`, `p.lon`.
/// Deux records avec les mêmes valeurs sont égaux (`==`).
typedef LatLon = ({double lat, double lon});

// Les calculs de distance (Haversine) et de cap arrivent à l'étape « Jeu GPS ».
