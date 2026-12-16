"""Each trust's jobs and what it does in a party, from bg-wiki.com (BGWiki:Trusts). Windower's own files don't have them."""
BY_ROLE = {
    'tank': """Amchuchu RUN/WAR; AAEV PLD/WHM; AAHM NIN/WAR; August PLD/WAR; Curilla PLD/PLD; Gessho NIN/WAR; Mnejing PLD/PLD; Rahal PLD/WAR;
        Rughadjeen PLD/PLD; Trion PLD/WAR; Valaineral PLD/WAR""",
    'melee': """Abenzio MNK/WAR; Abquhbah WAR/MNK; Aldo THF/NIN; Aldo (UC) THF/NIN; Areuhat WAR/PLD; AAGK SAM/DRG; AAMR BST/THF; Ayame SAM/SAM;
        Ayame (UC) SAM/WAR; Babban MNK/MNK; Balamor DRK/BLM; Chacharoon THF/RNG; Cid WAR/RNG; Darrcuiln WAR/RDM; Excenmille PLD/PLD;
        Excenmille [S] WAR/PLD; Fablinix THF/RDM; Flaviria (UC) DRG/WAR; Gilgamesh SAM/WAR; Halver PLD/WAR; Ingrid II WHM/WAR; I. Shield (UC) WAR/COR;
        Iroha SAM/WHM; Iroha II SAM/WHM; Iron Eater WAR/WAR; Jakoh (UC) THF/WAR; Klara WAR/WAR; Lehko Habhoka THF/BLM; Lhe Lhangavo MNK/WAR;
        Lhu Mhakaracca BST/WAR; Lilisette DNC/DNC; Lilisette II DNC/WAR; Lion THF/THF; Lion II THF/NIN; Luzaf COR/NIN; Maat MNK/THF; Maat (UC) MNK/WAR;
        Matsui-P NIN/BLM; Maximilian THF/NIN; Mayakov DNC/WAR; Mildaurion PLD/SAM; Morimar WAR/BST; Mumor DNC/WAR; Naja Salaheem MNK/WAR;
        Naja (UC) MNK/WAR; Naji WAR/WAR; Nanaa Mihgo THF/THF; Nashmeira PUP/WHM; Nashmeira II WHM/PUP; Noillurie SAM/PLD; Prishe MNK/WHM;
        Prishe II WHM/MNK; Rainemard RDM/PLD; Romaa Mihgo THF/WAR; Rongelouts WAR/WAR; Selh'teus PLD/SAM; Shikaree Z DRG/WHM; Tenzen SAM/SAM;
        Teodor BLM/DRK; Uka Totlihn DNC/WAR; Volker WAR/WAR; Zazarg MNK/MNK; Zeid DRK/DRK; Zeid II DRK/WAR""",
    'ranged': "Elivira RNG/WAR; Makki-Chebukki RNG/BLM; Margret RNG/THF; Najelith RNG/RNG; Semih Lafihna RNG/WAR; Tenzen II SAM/RNG",
    'attack magic': """Adelheid SCH/BLM; Ajido-Marujido BLM/RDM; AATT BLM/DRK; D. Shantotto BLM/DRK; Gadalar BLM/BLM; Ingrid WHM/WHM; Kayeel-Payeel BLM/SMN;
        Kukki-Chebukki BLM/BLM; Leonoyne BLM/PLD; Mumor II BLM/DNC; Ovjang RDM/BLM; Robel-Akbel BLM/SMN; Rosulatia BLM/DRK; Shantotto BLM/BLM;
        Shantotto II BLM/WHM; Ullegore BLM/DRK""",
    'healer': """Apururu (UC) WHM/RDM; Cherukiki WHM/BLM; Ferreous Coffin WHM/WAR; Karaha-Baruha WHM/SMN; Kupipi WHM/WHM; Mihli Aliapoh WHM/WHM;
        Monberaux PLD/RUN; Pieuje (UC) WHM/PLD; Yoran-Oran (UC) WHM/BLM; Ygnas WHM/PLD""",
    'support': """Arciela RDM/PLD; Arciela II RDM/BLM; Joachim BRD/WHM; King of Hearts RDM/WHM; Koru-Moru RDM/WHM; Qultada COR/RNG; Sylvie (UC) GEO/WHM;
        Ulmia BRD/BRD; Brygid GEO/BRD; Cornelia GEO/BRD; Kupofried GEO/BRD; Kuyin Hathdenna GEO/BRD; Moogle GEO/BRD; Sakura GEO/BRD; Star Sibyl GEO/BRD""",
}
TRUST_JOBS = {name: [jobs, role] for role, text in BY_ROLE.items() for name, jobs in (x.strip().rsplit(' ', 1) for x in text.split(';'))}
