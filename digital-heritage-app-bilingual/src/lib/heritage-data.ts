import { heritageImages, type HeritageImage } from "@/lib/heritage-images";

export type LocationScope = {
  id: string;
  division: "Sylhet Division";
  area:
    | "Jaintiapur"
    | "Sylhet Sadar"
    | "Gowainghat"
    | "Sreemangal"
    | "Kulaura";
};

export type HeritagePillar = {
  id: "places" | "food" | "culture";
  label: string;
  count: number;
  countLabel: string;
  icon: "building" | "bowl" | "community";
  tone: "green" | "terracotta" | "blue";
};

export type NearbyRecord = {
  id: string;
  distance: string;
  type: string;
  title: string;
  location: string;
  tone: "green" | "terracotta" | "blue";
};

export type HighlightMedia =
  | {
      kind: "image";
      image: HeritageImage;
      fit?: "cover" | "contain";
    }
  | {
      kind: "placeholder";
      icon: "bowl";
      label: string;
    };

export type HighlightRecord = {
  id: string;
  category: string;
  title: string;
  description: string;
  media: HighlightMedia;
  actionLabel: string;
  tone: "green" | "ochre" | "terracotta";
  location?: string;
  verificationStatus?: "UNDER_REVIEW";
  googlePlaceId?: string;
};

export type PlaceVaultRecord = {
  id: string;
  category: string;
  title: string;
  location: string;
  description: string;
  image: HeritageImage;
  area: LocationScope["area"];
  badgeTone: "ink" | "terracotta";
};

export type FoodVaultRecord = {
  id: string;
  registryId: string;
  category: "Food Heritage Candidate";
  title: string;
  location: string;
  area: LocationScope["area"];
  description: string;
  image: HeritageImage;
  imageFit: "contain";
  verificationStatus: "UNDER_REVIEW";
  googlePlaceId: string;
  source: HeritageSource;
  verificationNeeded: string[];
};

export type CultureVaultRecord = {
  id: string;
  registryId: string;
  category: "Living Folklore" | "Community Festival";
  classification:
    | "Living Folklore"
    | "Festivals"
    | "Community Traditions"
    | "Traditional Craft";
  title: string;
  titleBangla: string;
  location: string;
  area: "Sylhet Region" | "Moulvibazar";
  description: string;
  image: HeritageImage;
  verificationStatus: "SOURCE_REVIEW_PENDING" | "UNDER_REVIEW";
  actionLabel: "Explore Culture Record" | "Review Candidate";
};

export type CultureDetailRecord = CultureVaultRecord & {
  overview: string;
  historicalContext: string;
  practices: { title: string; description: string }[];
  significance: { title: string; description: string }[];
  documentationProtocol: string[];
  verificationNeeded: string[];
  related: CultureVaultRecord[];
  sources: HeritageSource[];
};

export type ConnectedHeritageRecord = {
  id: string;
  title: string;
  meta: string;
  image: HeritageImage;
  href?: string;
};

export type HeritageSource = {
  label: string;
  url: string;
};

export type MonumentDetailRecord = {
  id: string;
  registryId: string;
  statusLabel: string;
  title: string;
  titleBangla: string;
  chronology: string;
  location: string;
  coordinates: string;
  coordinateValue: string | null;
  image: HeritageImage;
  plateLabel: string;
  surveyLabel: string;
  historicalLineage: [string, string];
  significance: { title: string; description: string }[];
  visitingHours: string;
  terrain: string;
  etiquette: string;
  connected: ConnectedHeritageRecord[];
  sources: HeritageSource[];
};

export type ContributionPillar = {
  id: "places" | "food" | "culture";
  label: string;
  labelBangla: string;
  icon: "building" | "bowl" | "audio-wave";
};

export type ContributionLocation = {
  id: string;
  label: string;
};

export type ContributionDraft = {
  pillar: ContributionPillar["id"];
  title: string;
  location: string;
  landmark: string;
  description: string;
  hasTraditionBearer: boolean;
  traditionBearer: string;
};

/**
 * Prototype-only fixture content copied from the approved Stitch reference.
 * Nothing in this file is an authoritative or verified heritage record.
 */
export const demoDataStatus = "NON_AUTHORITATIVE_PROTOTYPE" as const;

export const locationScopes: LocationScope[] = [
  { id: "jaintiapur", division: "Sylhet Division", area: "Jaintiapur" },
  { id: "sylhet-sadar", division: "Sylhet Division", area: "Sylhet Sadar" },
  { id: "gowainghat", division: "Sylhet Division", area: "Gowainghat" },
  { id: "sreemangal", division: "Sylhet Division", area: "Sreemangal" },
  { id: "kulaura", division: "Sylhet Division", area: "Kulaura" },
];

export const heritagePillars: HeritagePillar[] = [
  {
    id: "places",
    label: "Places",
    count: 24,
    countLabel: "Dossiers",
    icon: "building",
    tone: "green",
  },
  {
    id: "food",
    label: "Food",
    count: 18,
    countLabel: "Recipes",
    icon: "bowl",
    tone: "terracotta",
  },
  {
    id: "culture",
    label: "Culture",
    count: 14,
    countLabel: "Living",
    icon: "community",
    tone: "blue",
  },
];

export const nearbyRecords: NearbyRecord[] = [
  {
    id: "megalithic-tombs",
    distance: "0.8 km",
    type: "Megaliths",
    title: "Megalithic Stone Tombs",
    location: "Bhatpara, Jaintiapur",
    tone: "green",
  },
  {
    id: "manipuri-weaving",
    distance: "3.2 km",
    type: "Living Craft",
    title: "Manipuri Weaving Guild",
    location: "Lamabazar Settlement",
    tone: "blue",
  },
];

export const highlightRecords: HighlightRecord[] = [
  {
    id: "jaintapur-rajbari",
    category: "Protected Monument",
    title: "Jaintapur Rajbari Ruins",
    description:
      "The fortified seat of the erstwhile Jaintia Kingdom, renowned for monolithic coronation stones and matriarchal royal assembly platforms.",
    media: {
      kind: "image",
      image: heritageImages.jaintapurRajbari,
      fit: "contain",
    },
    actionLabel: "Examine Record",
    tone: "green",
  },
  {
    id: "gopal-mishty-ghor-sylhet",
    category: "Food Heritage Candidate",
    title: "Gopal Mishty Ghor",
    description:
      "A Sylhet-city sweet shop included as a food heritage candidate while its history, founder, specialties, and cultural significance await reliable verification.",
    media: {
      kind: "image",
      image: heritageImages.gopalMishtyGhor,
      fit: "contain",
    },
    actionLabel: "Review Candidate",
    tone: "ochre",
    location: "Sylhet city",
    verificationStatus: "UNDER_REVIEW",
    googlePlaceId: "ChIJTQrFXgBVUDcR11cSClLYZek",
  },
  {
    id: "sylheti-dhamail",
    category: "Living Folklore",
    title: "Sylheti Dhamail Folk Dance",
    description:
      "Rhythmic communal clapping and circular pacing celebrating mystic lyrical verses penned by Radharaman Dutta in seasonal rites.",
    media: { kind: "image", image: heritageImages.sylhetiDhamail },
    actionLabel: "Listen & Observe",
    tone: "terracotta",
  },
];

export const placeVaultRecords: PlaceVaultRecord[] = [
  {
    id: "prithimpasha-zamindar-bari",
    category: "Historic Estate",
    title: "Prithimpasha Zamindar Bari",
    location: "Prithimpasha, Kulaura, Moulvibazar",
    description:
      "Also known as Prithimpasha Nawab Bari, this living zamindari-era estate includes residential buildings, an ornate imambara, a mosque, and a large pond with masonry ghats.",
    image: heritageImages.prithimpashaZamindarBari,
    area: "Kulaura",
    badgeTone: "ink",
  },
  {
    id: "shah-jalal-dargah-complex",
    category: "Sacred Heritage",
    title: "Shah Jalal Dargah Complex",
    location: "Dargah Mahalla, Sylhet Sadar",
    description:
      "An active shrine and mosque complex in central Sylhet associated with the fourteenth-century Sufi saint Shah Jalal and visited throughout the year.",
    image: heritageImages.shahJalalDargah,
    area: "Sylhet Sadar",
    badgeTone: "ink",
  },
  {
    id: "ali-amjad-clock-keane-bridge",
    category: "Colonial Landmark",
    title: "Ali Amjad's Clock & Keane Bridge",
    location: "Surma Riverfront, Sylhet Sadar",
    description:
      "Historic river gateway commissioned by Zamindar Ali Amjad Khan, exemplifying late 19th-century municipal iron engineering.",
    image: heritageImages.keaneBridgeClock,
    area: "Sylhet Sadar",
    badgeTone: "ink",
  },
  {
    id: "irabati-panthashala",
    category: "Historic Rest House",
    title: "Irabati Panthashala",
    location: "Near Sarighat, Jaintiapur, Sylhet",
    description:
      "A historic roadside structure associated with Princess Irabati, listed by the Department of Archaeology. Its original use and construction date require further research.",
    image: heritageImages.irabatiPanthashala,
    area: "Jaintiapur",
    badgeTone: "terracotta",
  },
];

export const foodVaultRecords: FoodVaultRecord[] = [
  {
    id: "gopal-mishty-ghor-sylhet",
    registryId: "PROTO-SYL-FOOD-001",
    category: "Food Heritage Candidate",
    title: "Gopal Mishty Ghor",
    location: "Sylhet city",
    area: "Sylhet Sadar",
    description:
      "A Sylhet-city sweet shop included as a food heritage candidate while its history, founder, specialties, and cultural significance await reliable verification.",
    image: heritageImages.gopalMishtyGhor,
    imageFit: "contain",
    verificationStatus: "UNDER_REVIEW",
    googlePlaceId: "ChIJTQrFXgBVUDcR11cSClLYZek",
    source: {
      label: "Gopal Mishty Ghor — Google Maps listing",
      url: "https://www.google.com/maps/search/?api=1&query=Gopal%20Mishty%20Ghor&query_place_id=ChIJTQrFXgBVUDcR11cSClLYZek",
    },
    verificationNeeded: [
      "Founding history and establishment date",
      "Founder or family lineage",
      "Signature sweets and traditional preparation methods",
      "Community significance supported by reliable local evidence",
      "Photograph creator and publication permission",
    ],
  },
];

export const cultureVaultRecords: CultureVaultRecord[] = [
  {
    id: "sylheti-dhamail",
    registryId: "PROTO-SYL-CULT-001",
    category: "Living Folklore",
    classification: "Living Folklore",
    title: "Sylheti Dhamail Folk Dance",
    titleBangla: "সিলেটি ধামাইল",
    location: "Greater Sylhet",
    area: "Sylhet Region",
    description:
      "A communal song-and-dance tradition associated with Sylheti celebrations, performed through circular movement, rhythmic clapping, and collective singing.",
    image: heritageImages.sylhetiDhamail,
    verificationStatus: "SOURCE_REVIEW_PENDING",
    actionLabel: "Explore Culture Record",
  },
  {
    id: "khasi-seng-kut-snem",
    registryId: "PROTO-MOU-CULT-002",
    category: "Community Festival",
    classification: "Community Traditions",
    title: "Khasi Seng Kut Snem",
    titleBangla: "খাসি সেং কুট স্নেম",
    location: "Kamalganj, Moulvibazar",
    area: "Moulvibazar",
    description:
      "A Khasi community observance included for careful cultural documentation while its local context and publication permissions undergo review.",
    image: heritageImages.sengKutSnem,
    verificationStatus: "UNDER_REVIEW",
    actionLabel: "Review Candidate",
  },
];

export const sylhetiDhamailRecord: CultureDetailRecord = {
  ...cultureVaultRecords[0],
  overview:
    "Dhamail is a communal performance tradition associated with Sylheti social and ceremonial gatherings. Participants commonly move in a circle while singing and clapping in rhythm. This prototype record remains under source review and should not be treated as an authoritative cultural registry entry.",
  historicalContext:
    "Published cultural accounts frequently associate Dhamail songs with the lyrical tradition of Radharaman Dutta. Further local research, oral testimony, and source comparison are required before presenting a definitive chronology.",
  practices: [
    {
      title: "Circular group formation",
      description: "Participants commonly move together in a circle.",
    },
    {
      title: "Rhythmic hand-clapping",
      description: "Interlocking clapping patterns help establish the pulse.",
    },
    {
      title: "Collective singing",
      description: "The performance combines group movement and song.",
    },
    {
      title: "Social and ceremonial gatherings",
      description: "Published accounts connect Dhamail with community occasions.",
    },
  ],
  significance: [
    {
      title: "Living Community Practice",
      description:
        "Dhamail is documented as a participatory form sustained through collective performance.",
    },
    {
      title: "Sylheti Musical Identity",
      description:
        "The tradition contributes to the musical and cultural identity associated with greater Sylhet.",
    },
    {
      title: "Intergenerational Cultural Memory",
      description:
        "Songs, movement, and social practice can carry cultural knowledge between generations.",
    },
  ],
  documentationProtocol: [
    "Obtain consent before photographing or recording participants.",
    "Do not publish restricted ceremonial knowledge.",
    "Record performer, community, location, occasion, and consent status.",
    "Avoid presenting one performance as representative of every Sylheti community.",
  ],
  verificationNeeded: [
    "Reliable historical chronology",
    "Community-reviewed terminology",
    "Regional variations",
    "Performer and tradition-bearer testimony",
    "Consent and publication level",
    "Additional academic or institutional sources",
  ],
  related: [cultureVaultRecords[1]],
  sources: [
    {
      label: "The Daily Star — Sylhet's Dhamail: an ode to joy and community",
      url: "https://www.thedailystar.net/lifestyle/spotlight/news/sylhets-dhamail-ode-joy-and-community-music-1892674",
    },
  ],
};

export const prithimpashaMonumentRecord: MonumentDetailRecord = {
  id: "prithimpasha-zamindar-bari",
  registryId: "PROTO-MOU-KUL-001",
  statusLabel: "Source Reviewed",
  title: "Prithimpasha Zamindar Bari",
  titleBangla: "পৃথিমপাশা জমিদার বাড়ি",
  chronology:
    "Zamindari-era residential estate • Approximately two centuries of heritage • Prithimpasha Nawab family",
  location: "Prithimpasha, Kulaura, Moulvibazar, Bangladesh",
  coordinates: "24.440881° N, 91.995096° E",
  coordinateValue: "24.440881, 91.995096",
  image: heritageImages.prithimpashaZamindarBari,
  plateLabel: "Plate I: Nawab Bari façade",
  surveyLabel: "User-supplied field image",
  historicalLineage: [
    "Prithimpasha Zamindar Bari, also known as Prithimpasha Nawab Bari, is a historic residential estate in Prithimpasha Union, Kulaura. The complex is associated with a zamindar family prominent in greater Sylhet during the British period; sources differ on its earliest chronology, so no single founding year is asserted here.",
    "The compound remains an occupied family residence. Its surviving ensemble includes residential buildings, a mosque, a Shia imambara, a large pond and masonry ghats. Muharram and Ashura observances connect the architecture to continuing religious and community practice.",
  ],
  significance: [
    {
      title: "Living Zamindari Residence",
      description:
        "Unlike an abandoned ruin, the estate continues to be inhabited and maintained by descendants of the Prithimpasha Nawab family.",
    },
    {
      title: "Architectural Ensemble",
      description:
        "Residential buildings, an ornamented mosque and imambara, a large pond and masonry ghats preserve a layered historic compound rather than a single isolated monument.",
    },
    {
      title: "Living Muharram Heritage",
      description:
        "The imambara remains connected with Muharram and Ashura observances, giving the estate continuing religious and community significance.",
    },
    {
      title: "Nawab Ali Amjad Khan Legacy",
      description:
        "The estate is closely associated with Nawab Ali Amjad Khan, remembered in regional public history and through the connected Ali Amjad's Clock in Sylhet city.",
    },
  ],
  visitingHours: "No fixed public hours; prior permission advised",
  terrain: "Residential compound with lawn, masonry paths and pond-side ghats",
  etiquette:
    "Request permission before entering, respect the private inner quarters, dress appropriately around religious spaces, and obtain consent before photographing residents or ceremonies.",
  connected: [
    {
      id: "ali-amjad-clock-keane-bridge",
      title: "Ali Amjad's Clock & Keane Bridge",
      meta: "Associated landmark • Sylhet city",
      image: heritageImages.keaneBridgeClock,
      href: "/places/ali-amjad-clock-keane-bridge",
    },
  ],
  sources: [
    {
      label: "Prithimpasha Nawab Bari, Kulaura — Moulvibazar District Administration",
      url: "https://moulvibazar.gov.bd/pages/static-pages/696ca212c4774958d7b92c57",
    },
    {
      label: "Muharram at Prithimpasha — Beautiful Bangladesh",
      url: "https://www.beautifulbangladesh.gov.bd/district-event/moulvibazar/events/52",
    },
    {
      label: "Moulvibazar District Development Plan — Government portal",
      url: "https://file.portal.gov.bd/uploads/e3e9f2a4-bb48-407d-9028-fa09960781f3/67a/ad6/669/67aad66692649338568767.pdf",
    },
    {
      label: "Tourist attraction: Prithimpasha Zamindar Bari — Jugantor",
      url: "https://www.jugantor.com/todays-paper/bangla-face/217960/পর্যটকের-আকর্ষণ-কুলাউড়ার-পৃথিমপাশা-জমিদার-বাড়ি",
    },
  ],
};

export const shahJalalMonumentRecord: MonumentDetailRecord = {
  id: "shah-jalal-dargah-complex",
  registryId: "PROTO-SYL-SAD-002",
  statusLabel: "Source Reviewed",
  title: "Shah Jalal Dargah Complex",
  titleBangla: "হযরত শাহজালাল (র.)-এর দরগাহ",
  chronology:
    "Fourteenth-century association • Living Sufi shrine complex • Central Sylhet",
  location: "Dargah Mahalla, Sylhet Sadar, Bangladesh",
  coordinates: "24.902592° N, 91.866589° E",
  coordinateValue: "24.902592, 91.866589",
  image: heritageImages.shahJalalDargah,
  plateLabel: "Plate I: Dargah complex entrance",
  surveyLabel: "User-supplied prototype image",
  historicalLineage: [
    "The dargah in central Sylhet is associated with Shah Jalal, the Sufi figure linked in historical and official regional accounts to Sylhet in the early fourteenth century. His shrine became an enduring reference point in the religious and cultural memory of the region, although sources differ on parts of his biography and chronology.",
    "The hilltop complex is centred on Shah Jalal's tomb and includes active prayer and visitor spaces. Government tourism records describe it as a year-round place of pilgrimage. Stories about miraculous objects, animals and events remain important community traditions, but this prototype treats them as belief and folklore rather than independently verified history.",
  ],
  significance: [
    {
      title: "Regional Sufi Heritage",
      description:
        "The complex preserves the memory of a major Sufi figure whose name is closely associated with Sylhet's religious history.",
    },
    {
      title: "Living Pilgrimage Site",
      description:
        "It remains an active destination for prayer, remembrance and year-round visitation rather than a static monument.",
    },
    {
      title: "Historic Urban Landmark",
      description:
        "Its hilltop setting in Dargah Mahalla forms a long-established landmark within central Sylhet.",
    },
    {
      title: "Community Memory",
      description:
        "Continuing devotional practice, oral traditions and public visitation connect the site to generations of local memory.",
    },
  ],
  visitingHours: "Active religious site; confirm access locally before visiting",
  terrain: "Busy hilltop shrine and mosque complex with steps and courtyards",
  etiquette:
    "Dress respectfully, keep prayer areas clear, follow instructions from site caretakers, and obtain consent before photographing people, worship or restricted spaces.",
  connected: [
    {
      id: "ali-amjad-clock-keane-bridge",
      title: "Ali Amjad's Clock & Keane Bridge",
      meta: "Associated city landmark • Sylhet",
      image: heritageImages.keaneBridgeClock,
      href: "/places/ali-amjad-clock-keane-bridge",
    },
  ],
  sources: [
    {
      label: "Shrine of Hazrat Shah Jalal (R) — Bangladesh Tourism Board",
      url: "https://www.beautifulbangladesh.gov.bd/district-destination/sylhet/landmarks/126",
    },
    {
      label: "Shah Jalal Dargah tourist spot — Sylhet District Administration",
      url: "https://sylhet.gov.bd/pages/tourist-spot/696ca15383f6c1a51f3ab45a",
    },
    {
      label: "Mazar — Banglapedia",
      url: "https://en.banglapedia.org/index.php/Mazar",
    },
    {
      label: "Shah Jalal of Sylhet — Archaeological Survey of India archive",
      url: "https://ignca.gov.in/Asi_data/42212.pdf",
    },
  ],
};

export const aliAmjadKeaneBridgeRecord: MonumentDetailRecord = {
  id: "ali-amjad-clock-keane-bridge",
  registryId: "PROTO-SYL-SAD-003",
  statusLabel: "Source Reviewed",
  title: "Ali Amjad's Clock & Keane Bridge",
  titleBangla: "আলী আমজাদের ঘড়ি ও কীন ব্রিজ",
  chronology:
    "Clock tower: 1874 • Keane Bridge: opened 1936 • Surma Riverfront",
  location: "Chandnighat, Surma Riverfront, Sylhet Sadar, Bangladesh",
  coordinates: "24.887970° N, 91.867934° E",
  coordinateValue: "24.887970, 91.867934",
  image: heritageImages.keaneBridgeClock,
  plateLabel: "Plate I: Clock tower and Keane Bridge",
  surveyLabel: "Shafqat Rabbi • CC BY 2.0",
  historicalLineage: [
    "Ali Amjad's Clock is a nineteenth-century clock tower beside Chandnighat on the north bank of the Surma River. Government and published accounts consistently date it to 1874 and connect it with the Prithimpasha zamindar family. They differ on whether Ali Amjad Khan or his father, Ali Ahmed Khan, initiated the structure, so this prototype records the disagreement rather than assigning a definitive patron.",
    "Keane Bridge belongs to a later chapter of the riverfront. Construction began in the 1930s, and the iron-and-steel bridge opened in 1936, named after Michael Keane, then governor of Assam. It linked the two sides of Sylhet across the Surma, was damaged during the 1971 Liberation War, and underwent post-war repair and reconstruction, including work completed in 1977.",
  ],
  significance: [
    {
      title: "Paired City Icons",
      description:
        "The adjacent clock tower and bridge form one of Sylhet's most recognisable riverfront ensembles despite being built decades apart.",
    },
    {
      title: "Public Timekeeping Heritage",
      description:
        "The 1874 clock recalls an era when a prominent public clock helped residents and travellers coordinate daily activity.",
    },
    {
      title: "Engineering Heritage",
      description:
        "Keane Bridge preserves the visual character of a twentieth-century steel crossing and its historic role in connecting the city's two riverbanks.",
    },
    {
      title: "Damage, Repair and Continuity",
      description:
        "Both landmarks have histories of wartime damage, repair and continuing public concern for their preservation.",
    },
  ],
  visitingHours: "Open riverfront setting; confirm current bridge access locally",
  terrain: "Busy urban riverfront with bridge approaches, steps and mixed traffic",
  etiquette:
    "Use designated pedestrian space, follow current traffic and maintenance restrictions, do not climb the clock structure, and avoid blocking local movement while photographing the landmarks.",
  connected: [
    {
      id: "prithimpasha-zamindar-bari",
      title: "Prithimpasha Zamindar Bari",
      meta: "Estate associated with clock patronage • Kulaura",
      image: heritageImages.prithimpashaZamindarBari,
      href: "/places/prithimpasha-zamindar-bari",
    },
  ],
  sources: [
    {
      label: "Sylhet district heritage — District Administration",
      url: "https://sylhet.gov.bd/pages/static-pages/696cb362c4774958d7ba0699",
    },
    {
      label: "Sylhet district heritage guide — Bangladesh National Portal",
      url: "https://file.portal.gov.bd/uploads/a4f2f2b2-fdfd-4916-9a4d-8cd5d6d0efb2/640/c3b/826/640c3b8268d9e125774630.pdf",
    },
    {
      label: "Keane Bridge structural study — IABSE-JSCE conference",
      url: "https://www.iabse-bd.org/2020/pdf/17.pdf",
    },
    {
      label: "Symbols of Sylhet — Prothom Alo",
      url: "https://www.prothomalo.com/bangladesh/district/সিলেটের-প্রতীক-যেসব-স্থাপনা",
    },
    {
      label: "Bridge access report — The Financial Express",
      url: "https://today.thefinancialexpress.com.bd/public/country/sylhets-risky-keane-bridge-opened-for-2-wheelers-1758034224",
    },
  ],
};

export const irabatiPanthashalaRecord: MonumentDetailRecord = {
  id: "irabati-panthashala",
  registryId: "PROTO-SYL-JAI-004",
  statusLabel: "Source Reviewed",
  title: "Irabati Panthashala",
  titleBangla: "ইরাবতী পান্থশালা",
  chronology:
    "Jaintia regional heritage • Construction date unresolved • Historic roadside structure",
  location: "Near Sarighat, Sylhet–Tamabil Road, Jaintiapur, Sylhet",
  coordinates: "Coordinates pending verification",
  coordinateValue: null,
  image: heritageImages.irabatiPanthashala,
  plateLabel: "Plate I: Irabati Panthashala",
  surveyLabel: "CC BY-SA 4.0 • 2016",
  historicalLineage: [
    "Irabati Panthashala is listed among Sylhet's archaeological sites by the Department of Archaeology. The Sylhet District Administration describes a historic structure named after Princess Irabati of the Jaintia kingdom, just beyond Sarighat on the route toward Jaintiapur and Lalakhal. The reviewed sources do not establish a reliable construction date.",
    "Published accounts offer different interpretations of its original role: a resting place for Princess Iradevi, or a rest house for pilgrims. The Daily Star describes a combination of local, Mughal and Bengali architectural influences. These accounts help explain its heritage context, while its founding history and original function remain open to further documentary and local research.",
  ],
  significance: [
    {
      title: "Archaeological Recognition",
      description:
        "The structure appears in the Department of Archaeology's lists of sites and important archaeological remains in Sylhet.",
    },
    {
      title: "Jaintia Cultural Memory",
      description:
        "Its association with Princess Irabati connects the structure to the remembered heritage of the Jaintia region.",
    },
    {
      title: "Architectural Detail",
      description:
        "The credited photograph documents a sloping roof, small arched openings and decorative relief on weathered masonry.",
    },
    {
      title: "Historic Roadside Setting",
      description:
        "Its location near Sarighat connects it with the route toward Jaintiapur and Lalakhal described in district tourism records.",
    },
  ],
  visitingHours: "No confirmed public hours; check access locally",
  terrain: "Roadside setting with low-lying masonry and surrounding road traffic",
  etiquette:
    "Approach carefully from a safe roadside stopping point, follow any site restrictions, avoid climbing or touching fragile masonry, and leave the structure and its surroundings undisturbed.",
  connected: [
    {
      id: "jaintapur-rajbari",
      title: "Jaintapur Rajbari Ruins",
      meta: "Related Jaintia heritage • Jaintiapur",
      image: heritageImages.jaintapurRajbari,
    },
  ],
  sources: [
    {
      label: "Archaeological site list — Department of Archaeology",
      url: "https://archaeology.gov.bd/site/page/33b15f5f-82e4-426a-8028-c39f221a468d/সকল-তালিকা",
    },
    {
      label: "Sylhet archaeological heritage — Department of Archaeology",
      url: "https://archaeology.gov.bd/site/page/cd26207f-d030-483e-a91f-affa89cb32bf/-",
    },
    {
      label: "Lalakhal and the Sarighat route — Sylhet District Administration",
      url: "https://sylhet.gov.bd/pages/tourist-spot/696ca15383f6c1a51f3ab456",
    },
    {
      label: "Archaeological travel in Sylhet — The Daily Star",
      url: "https://online-bn.thedailystar.net/news/bangladesh/news-662796",
    },
  ],
};

export const contributionPillars: ContributionPillar[] = [
  { id: "places", label: "Places", labelBangla: "স্থান ও স্থাপত্য", icon: "building" },
  { id: "food", label: "Food", labelBangla: "খাদ্য ঐতিহ্য", icon: "bowl" },
  { id: "culture", label: "Culture", labelBangla: "লোকসংস্কৃতি", icon: "audio-wave" },
];

export const contributionLocations: ContributionLocation[] = [
  { id: "jaintapur", label: "Jaintapur, Sylhet / জৈন্তাপুর, সিলেট" },
  { id: "gowainghat", label: "Gowainghat, Sylhet / গোয়াইনঘাট" },
  { id: "sreemangal", label: "Sreemangal, Moulvibazar / শ্রীমঙ্গল" },
  { id: "paharpur", label: "Paharpur, Naogaon / পাহাড়পুর" },
  { id: "bagerhat", label: "Bagerhat Sadar / বাগেরহাট সদর" },
  { id: "other", label: "Other / অন্যান্য অঞ্চল..." },
];

export const defaultContributionDraft: ContributionDraft = {
  pillar: "places",
  title: "Bhobanipur Ancient Menhir",
  location: "jaintapur",
  landmark: "Khaiyachhara Pathar Para",
  description:
    "Ancient upright stone slabs attributed to Khasi-Jaintia matriarchal tribal assemblies, locally acknowledged as ancestral boundary markers.",
  hasTraditionBearer: true,
  traditionBearer: "Samsun Nahar (Sylheti Dialect Narrator, Age 74)",
};
