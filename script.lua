-- =====================================================================
-- KAYQUE-SCRIPTS | AUTO FARM, SMART BATTLE & AUTO HEAL (v67)
-- =====================================================================
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local antigo = PlayerGui:FindFirstChild("AutoFarmMenuUI")
if antigo then
    antigo:Destroy()
end

-- =====================================================================
-- CONFIGURAÇÕES E PONTOS CALIBRADOS
-- =====================================================================
local Config = {
    FarmAtivo = false,
    AntiAFK = true,
    UITheme = "Midnight",
    UISize = 100,
    SeasonalAuto = false,
    GuardTimeout = 45,
    AutoLearnMoves = true,
    LearnFarm = true,
    LearnReplace = true,
    LearnSkipUnsafe = true,
    SmartBattle = true,
    Watchdog = true,
    HealNeed = true,
    HealDead = 2,
    HealPP = true,
    SmartRecovery = true,
    XPFocus = false,
    XPTarget = "",
    SmartPotion = false,
    SmartRevive = false,
    PotionThreshold = 30,
    AutoHeal = false,
    HealRoute = false, -- rota manual entre mapas, opcional
    HealIntervalo = 15,
    AndarMato = true,
    FarmNPC = false, -- selecao do treinador vale somente nesta sessao
    FarmSemMato = true,
    ForcarCaverna = false,
    AutoBatalha = true,
    AutoTroca = true,
    AtaqueEstrategico = true,
    TrocaEstrategica = true,
    TrocaSemPP = true,
    AutoCaptura = false,
    CapturaRun = false, -- so tem efeito quando AutoCaptura esta ligado
    RecusarApelido = true,
}

local Captura = { nomes = {}, selecionados = {}, ultimo = -math.huge, atualizarLista = function() end, atualizarBolas = function() end }
function Captura.normalizar(nome)
    return (string.lower(tostring(nome or "")):gsub("é", "e"):gsub("É", "e"):gsub("’", "'"):gsub("[%s%p]", ""))
end
do
    local catalogo = [=[
Bulbasaur|Ivysaur|Venusaur|Charmander|Charmeleon|Charizard|Squirtle|Wartortle|Blastoise|Caterpie|Metapod|Butterfree|Weedle|Kakuna|Beedrill|Pidgey|Pidgeotto|Pidgeot|Rattata|Raticate|Spearow|Fearow|Ekans|Arbok|Pikachu|Raichu|Sandshrew|Sandslash|Nidoran♀|Nidorina|Nidoqueen|Nidoran♂|Nidorino|Nidoking|Clefairy|Clefable|Vulpix|Ninetales|Jigglypuff|Wigglytuff|Zubat|Golbat|Oddish|Gloom|Vileplume|Paras|Parasect|Venonat|Venomoth|Diglett|Dugtrio|Meowth|Persian|Psyduck|Golduck|Mankey|Primeape|Growlithe|Arcanine|Poliwag|Poliwhirl|Poliwrath|Abra|Kadabra|Alakazam|Machop|Machoke|Machamp|Bellsprout|Weepinbell|Victreebel|Tentacool|Tentacruel|Geodude|Graveler|Golem|Ponyta|Rapidash|Slowpoke|Slowbro|Magnemite|Magneton|Farfetch'd|Doduo|Dodrio|Seel|Dewgong|Grimer|Muk|Shellder|Cloyster|Gastly|Haunter|Gengar|Onix|Drowzee|Hypno|Krabby|Kingler|Voltorb|Electrode|Exeggcute|Exeggutor|Cubone|Marowak|Hitmonlee|Hitmonchan|Lickitung|Koffing|Weezing|Rhyhorn|Rhydon|Chansey|Tangela|Kangaskhan|Horsea|Seadra|Goldeen|Seaking|Staryu|Starmie|Mr. Mime|Scyther|Jynx|Electabuzz|Magmar|Pinsir|Tauros|Magikarp|Gyarados|Lapras|Ditto|Eevee|Vaporeon|Jolteon|Flareon|Porygon|Omanyte|Omastar|Kabuto|Kabutops|Aerodactyl|Snorlax|Articuno|Zapdos|Moltres|Dratini|Dragonair|Dragonite|Mewtwo|Mew
Chikorita|Bayleef|Meganium|Cyndaquil|Quilava|Typhlosion|Totodile|Croconaw|Feraligatr|Sentret|Furret|Hoothoot|Noctowl|Ledyba|Ledian|Spinarak|Ariados|Crobat|Chinchou|Lanturn|Pichu|Cleffa|Igglybuff|Togepi|Togetic|Natu|Xatu|Mareep|Flaaffy|Ampharos|Bellossom|Marill|Azumarill|Sudowoodo|Politoed|Hoppip|Skiploom|Jumpluff|Aipom|Sunkern|Sunflora|Yanma|Wooper|Quagsire|Espeon|Umbreon|Murkrow|Slowking|Misdreavus|Unown|Wobbuffet|Girafarig|Pineco|Forretress|Dunsparce|Gligar|Steelix|Snubbull|Granbull|Qwilfish|Scizor|Shuckle|Heracross|Sneasel|Teddiursa|Ursaring|Slugma|Magcargo|Swinub|Piloswine|Corsola|Remoraid|Octillery|Delibird|Mantine|Skarmory|Houndour|Houndoom|Kingdra|Phanpy|Donphan|Porygon2|Stantler|Smeargle|Tyrogue|Hitmontop|Smoochum|Elekid|Magby|Miltank|Blissey|Raikou|Entei|Suicune|Larvitar|Pupitar|Tyranitar|Lugia|Ho-Oh|Celebi
Treecko|Grovyle|Sceptile|Torchic|Combusken|Blaziken|Mudkip|Marshtomp|Swampert|Poochyena|Mightyena|Zigzagoon|Linoone|Wurmple|Silcoon|Beautifly|Cascoon|Dustox|Lotad|Lombre|Ludicolo|Seedot|Nuzleaf|Shiftry|Taillow|Swellow|Wingull|Pelipper|Ralts|Kirlia|Gardevoir|Surskit|Masquerain|Shroomish|Breloom|Slakoth|Vigoroth|Slaking|Nincada|Ninjask|Shedinja|Whismur|Loudred|Exploud|Makuhita|Hariyama|Azurill|Nosepass|Skitty|Delcatty|Sableye|Mawile|Aron|Lairon|Aggron|Meditite|Medicham|Electrike|Manectric|Plusle|Minun|Volbeat|Illumise|Roselia|Gulpin|Swalot|Carvanha|Sharpedo|Wailmer|Wailord|Numel|Camerupt|Torkoal|Spoink|Grumpig|Spinda|Trapinch|Vibrava|Flygon|Cacnea|Cacturne|Swablu|Altaria|Zangoose|Seviper|Lunatone|Solrock|Barboach|Whiscash|Corphish|Crawdaunt|Baltoy|Claydol|Lileep|Cradily|Anorith|Armaldo|Feebas|Milotic|Castform|Kecleon|Shuppet|Banette|Duskull|Dusclops|Tropius|Chimecho|Absol|Wynaut|Snorunt|Glalie|Spheal|Sealeo|Walrein|Clamperl|Huntail|Gorebyss|Relicanth|Luvdisc|Bagon|Shelgon|Salamence|Beldum|Metang|Metagross|Regirock|Regice|Registeel|Latias|Latios|Kyogre|Groudon|Rayquaza|Jirachi|Deoxys
Turtwig|Grotle|Torterra|Chimchar|Monferno|Infernape|Piplup|Prinplup|Empoleon|Starly|Staravia|Staraptor|Bidoof|Bibarel|Kricketot|Kricketune|Shinx|Luxio|Luxray|Budew|Roserade|Cranidos|Rampardos|Shieldon|Bastiodon|Burmy|Wormadam|Mothim|Combee|Vespiquen|Pachirisu|Buizel|Floatzel|Cherubi|Cherrim|Shellos|Gastrodon|Ambipom|Drifloon|Drifblim|Buneary|Lopunny|Mismagius|Honchkrow|Glameow|Purugly|Chingling|Stunky|Skuntank|Bronzor|Bronzong|Bonsly|Mime Jr.|Happiny|Chatot|Spiritomb|Gible|Gabite|Garchomp|Munchlax|Riolu|Lucario|Hippopotas|Hippowdon|Skorupi|Drapion|Croagunk|Toxicroak|Carnivine|Finneon|Lumineon|Mantyke|Snover|Abomasnow|Weavile|Magnezone|Lickilicky|Rhyperior|Tangrowth|Electivire|Magmortar|Togekiss|Yanmega|Leafeon|Glaceon|Gliscor|Mamoswine|Porygon-Z|Gallade|Probopass|Dusknoir|Froslass|Rotom|Uxie|Mesprit|Azelf|Dialga|Palkia|Heatran|Regigigas|Giratina|Cresselia|Phione|Manaphy|Darkrai|Shaymin|Arceus
Victini|Snivy|Servine|Serperior|Tepig|Pignite|Emboar|Oshawott|Dewott|Samurott|Patrat|Watchog|Lillipup|Herdier|Stoutland|Purrloin|Liepard|Pansage|Simisage|Pansear|Simisear|Panpour|Simipour|Munna|Musharna|Pidove|Tranquill|Unfezant|Blitzle|Zebstrika|Roggenrola|Boldore|Gigalith|Woobat|Swoobat|Drilbur|Excadrill|Audino|Timburr|Gurdurr|Conkeldurr|Tympole|Palpitoad|Seismitoad|Throh|Sawk|Sewaddle|Swadloon|Leavanny|Venipede|Whirlipede|Scolipede|Cottonee|Whimsicott|Petilil|Lilligant|Basculin|Sandile|Krokorok|Krookodile|Darumaka|Darmanitan|Maractus|Dwebble|Crustle|Scraggy|Scrafty|Sigilyph|Yamask|Cofagrigus|Tirtouga|Carracosta|Archen|Archeops|Trubbish|Garbodor|Zorua|Zoroark|Minccino|Cinccino|Gothita|Gothorita|Gothitelle|Solosis|Duosion|Reuniclus|Ducklett|Swanna|Vanillite|Vanillish|Vanilluxe|Deerling|Sawsbuck|Emolga|Karrablast|Escavalier|Foongus|Amoonguss|Frillish|Jellicent|Alomomola|Joltik|Galvantula|Ferroseed|Ferrothorn|Klink|Klang|Klinklang|Tynamo|Eelektrik|Eelektross|Elgyem|Beheeyem|Litwick|Lampent|Chandelure|Axew|Fraxure|Haxorus|Cubchoo|Beartic|Cryogonal|Shelmet|Accelgor|Stunfisk|Mienfoo|Mienshao|Druddigon|Golett|Golurk|Pawniard|Bisharp|Bouffalant|Rufflet|Braviary|Vullaby|Mandibuzz|Heatmor|Durant|Deino|Zweilous|Hydreigon|Larvesta|Volcarona|Cobalion|Terrakion|Virizion|Tornadus|Thundurus|Reshiram|Zekrom|Landorus|Kyurem|Keldeo|Meloetta|Genesect
Chespin|Quilladin|Chesnaught|Fennekin|Braixen|Delphox|Froakie|Frogadier|Greninja|Bunnelby|Diggersby|Fletchling|Fletchinder|Talonflame|Scatterbug|Spewpa|Vivillon|Litleo|Pyroar|Flabébé|Floette|Florges|Skiddo|Gogoat|Pancham|Pangoro|Furfrou|Espurr|Meowstic|Honedge|Doublade|Aegislash|Spritzee|Aromatisse|Swirlix|Slurpuff|Inkay|Malamar|Binacle|Barbaracle|Skrelp|Dragalge|Clauncher|Clawitzer|Helioptile|Heliolisk|Tyrunt|Tyrantrum|Amaura|Aurorus|Sylveon|Hawlucha|Dedenne|Carbink|Goomy|Sliggoo|Goodra|Klefki|Phantump|Trevenant|Pumpkaboo|Gourgeist|Bergmite|Avalugg|Noibat|Noivern|Xerneas|Yveltal|Zygarde|Diancie|Hoopa|Volcanion
Rowlet|Dartrix|Decidueye|Litten|Torracat|Incineroar|Popplio|Brionne|Primarina|Pikipek|Trumbeak|Toucannon|Yungoos|Gumshoos|Grubbin|Charjabug|Vikavolt|Crabrawler|Crabominable|Oricorio|Cutiefly|Ribombee|Rockruff|Lycanroc|Wishiwashi|Mareanie|Toxapex|Mudbray|Mudsdale|Dewpider|Araquanid|Fomantis|Lurantis|Morelull|Shiinotic|Salandit|Salazzle|Stufful|Bewear|Bounsweet|Steenee|Tsareena|Comfey|Oranguru|Passimian|Wimpod|Golisopod|Sandygast|Palossand|Pyukumuku|Type: Null|Silvally|Minior|Komala|Turtonator|Togedemaru|Mimikyu|Bruxish|Drampa|Dhelmise|Jangmo-o|Hakamo-o|Kommo-o|Tapu Koko|Tapu Lele|Tapu Bulu|Tapu Fini|Cosmog|Cosmoem|Solgaleo|Lunala|Nihilego|Buzzwole|Pheromosa|Xurkitree|Celesteela|Kartana|Guzzlord|Necrozma|Magearna|Marshadow|Poipole|Naganadel|Stakataka|Blacephalon|Zeraora|Meltan|Melmetal
Grookey|Thwackey|Rillaboom|Scorbunny|Raboot|Cinderace|Sobble|Drizzile|Inteleon|Skwovet|Greedent|Rookidee|Corvisquire|Corviknight|Blipbug|Dottler|Orbeetle|Nickit|Thievul|Gossifleur|Eldegoss|Wooloo|Dubwool|Chewtle|Drednaw|Yamper|Boltund|Rolycoly|Carkol|Coalossal|Applin|Flapple|Appletun|Silicobra|Sandaconda|Cramorant|Arrokuda|Barraskewda|Toxel|Toxtricity|Sizzlipede|Centiskorch|Clobbopus|Grapploct|Sinistea|Polteageist|Hatenna|Hattrem|Hatterene|Impidimp|Morgrem|Grimmsnarl|Obstagoon|Perrserker|Cursola|Sirfetch'd|Mr. Rime|Runerigus|Milcery|Alcremie|Falinks|Pincurchin|Snom|Frosmoth|Stonjourner|Eiscue|Indeedee|Morpeko|Cufant|Copperajah|Dracozolt|Arctozolt|Dracovish|Arctovish|Duraludon|Dreepy|Drakloak|Dragapult|Zacian|Zamazenta|Eternatus|Kubfu|Urshifu|Zarude|Regieleki|Regidrago|Glastrier|Spectrier|Calyrex|Wyrdeer|Kleavor|Ursaluna|Basculegion|Sneasler|Overqwil|Enamorus
Sprigatito|Floragato|Meowscarada|Fuecoco|Crocalor|Skeledirge|Quaxly|Quaxwell|Quaquaval|Lechonk|Oinkologne|Tarountula|Spidops|Nymble|Lokix|Pawmi|Pawmo|Pawmot|Tandemaus|Maushold|Fidough|Dachsbun|Smoliv|Dolliv|Arboliva|Squawkabilly|Nacli|Naclstack|Garganacl|Charcadet|Armarouge|Ceruledge|Tadbulb|Bellibolt|Wattrel|Kilowattrel|Maschiff|Mabosstiff|Shroodle|Grafaiai|Bramblin|Brambleghast|Toedscool|Toedscruel|Klawf|Capsakid|Scovillain|Rellor|Rabsca|Flittle|Espathra|Tinkatink|Tinkatuff|Tinkaton|Wiglett|Wugtrio|Bombirdier|Finizen|Palafin|Varoom|Revavroom|Cyclizar|Orthworm|Glimmet|Glimmora|Greavard|Houndstone|Flamigo|Cetoddle|Cetitan|Veluza|Dondozo|Tatsugiri|Annihilape|Clodsire|Farigiraf|Dudunsparce|Kingambit|Great Tusk|Scream Tail|Brute Bonnet|Flutter Mane|Slither Wing|Sandy Shocks|Iron Treads|Iron Bundle|Iron Hands|Iron Jugulis|Iron Moth|Iron Thorns|Frigibax|Arctibax|Baxcalibur|Gimmighoul|Gholdengo|Wo-Chien|Chien-Pao|Ting-Lu|Chi-Yu|Roaring Moon|Iron Valiant|Koraidon|Miraidon|Walking Wake|Iron Leaves|Dipplin|Poltchageist|Sinistcha|Okidogi|Munkidori|Fezandipiti|Ogerpon|Archaludon|Hydrapple|Gouging Fire|Raging Bolt|Iron Boulder|Iron Crown|Terapagos|Pecharunt
]=]
    for nome in catalogo:gmatch("[^|\n\r]+") do table.insert(Captura.nomes,nome) end
    -- Nomes especiais distintos encontrados no catalogo publicado.
    for _, nome in ipairs({"Ghost", "Star Platinum", "Rubble", "Enderman", "Steve", "Rayceus", "Acernatus"}) do
        table.insert(Captura.nomes,nome)
    end
    table.sort(Captura.nomes,function(a,b) return a:lower() < b:lower() end)
end
function Captura.quantidade()
    local n = 0
    for _ in pairs(Captura.selecionados) do n += 1 end
    return n
end
local Pontos = {
    Fight    = { nome = "Botao Fight",    rx = nil, ry = nil, cor = nil, inst = nil },
    Golpe1   = { nome = "Golpe 1",        rx = nil, ry = nil, cor = nil, inst = nil },
    Golpe2   = { nome = "Golpe 2",        rx = nil, ry = nil, cor = nil, inst = nil },
    Golpe3   = { nome = "Golpe 3",        rx = nil, ry = nil, cor = nil, inst = nil },
    Golpe4   = { nome = "Golpe 4",        rx = nil, ry = nil, cor = nil, inst = nil },
    MenuGolpes = { nome = "Cancel (detector)", rx = nil, ry = nil, cor = nil, inst = nil },
    Bag = {nome = "Botao Bag"},
    Pokebola = {nome = "Item Pokebola"},
    Use = {nome = "Botao Use"},
    NoApelido = {nome = "Botao No (apelido)"},
 }
-- Apenas captura conserva configuracao visual opcional/legada.
local OrdemCalibracao = {} -- captura reconhecida pela interface nativa
local trocasConfirmadas = 0
local atualizarEquipeUI = function() end
local OrdemGolpesCalibrados = { "Golpe1", "Golpe2", "Golpe3", "Golpe4" }

local calibrandoChave = nil
local passoPatrulha = 0
local golpesSemPP = {}
-- V23: PP independente por posicao da equipe. A leitura da tela e autoritativa
-- para o cliente; a contagem manual e uma estimativa, nunca um dado do servidor.
local PP = {ativo = 1, editando = 1, slots = {}, pendente = nil, caixas = {},
    atualizar = function() end, status = "Leitura automatica"}
for i=1,6 do PP.slots[i] = {} end
function PP.parse(texto)
    local a,b = tostring(texto or ""):match("^%s*(%d+)%s*/%s*(%d+)%s*$")
    a,b = tonumber(a),tonumber(b)
    if a and b and b>=1 and b<=99 and a<=b then return a,b end
    return nil,nil
end
function PP.registrar(slot,chave,atual,maximo,fonte)
    if not PP.slots[slot] then return end
    if atual==nil then PP.slots[slot][chave]=nil; return end
    PP.slots[slot][chave]={atual=atual,maximo=maximo,fonte=fonte}
end
function PP.mudarAtivo(slot)
    if PP.pendente and PP.pendente.slot then
        PP.registrar(PP.pendente.slot,PP.pendente.chave,nil,nil,nil)
    end
    PP.ativo=slot
    PP.pendente=nil
    if slot then PP.editando=slot end
    PP.atualizar(true)
end
-- V22: persistencia local. Somente configuracoes; nenhuma Instance e serializada.
local Save = {
    arquivo = "KayqueScripts_V22_" .. tostring(game.PlaceId) .. "_" .. tostring(LocalPlayer.UserId) .. ".json",
    http = game:GetService("HttpService"),
    status = "Save: aguardando",
    aba = "Farm",
    somenteSelecionados = false,
    pronto = false,
    pendente = false,
}
Save.disponivel = type(readfile) == "function" and type(writefile) == "function"
function Save.mensagem(txt)
    Save.status = txt
    if Save.label and Save.label.Parent then Save.label.Text = txt end
end
function Save.numero(v, minimo, maximo)
    return type(v) == "number" and v == v and v >= minimo and v <= maximo
end
function Save.assinaturas(t)
    local resultado = {}
    if type(t) == "table" then
        for chave, valor in pairs(t) do
            if type(chave) == "string" and #chave <= 4096 and valor then
                resultado[chave] = true
            end
        end
    end
    return resultado
end
function Save.snapshot()
    local dados = {versao = 1, estrategiaRev = 28, learnRev = 52, config = {}, pontos = {}, nomesExtras = {}, capturados = {}, capturaRev = 58, aba = Save.aba, somenteSelecionados = Save.somenteSelecionados}
    for k, v in pairs(Config) do dados.config[k] = v end
    -- O interruptor geral e uma acao de sessao: nunca inicia sozinho ao carregar.
    dados.config.FarmAtivo = false
    dados.config.FarmNPC = false
    dados.healProfiles = Save.healProfiles or {}
    for _, nome in ipairs(Captura.nomes) do
        if not Save.catalogoOriginal[Captura.normalizar(nome)] then table.insert(dados.nomesExtras, nome) end
    end
    for _, nome in pairs(Captura.selecionados) do table.insert(dados.capturados, nome) end
    table.sort(dados.capturados)
    for chave, pt in pairs(Pontos) do
        if pt.rx and pt.ry then
            dados.pontos[chave] = {
                rx = pt.rx, ry = pt.ry,
                cor = pt.cor and {pt.cor.R, pt.cor.G, pt.cor.B} or nil,
                caminho = pt.caminho,
                classe = pt.inst and pt.inst.ClassName or pt.classe,
                nomeInst = pt.inst and pt.inst.Name or pt.nomeInst,
                assinaturaControle = Save.assinaturas(pt.assinaturaControle),
            }
        end
    end
    return dados
end
function Save.gravar()
    if not Save.disponivel then Save.mensagem("Save indisponivel: sem acesso a arquivos locais"); return false end
    local ok, err = pcall(function()
        writefile(Save.arquivo, Save.http:JSONEncode(Save.snapshot()))
    end)
    if ok then Save.mensagem("Salvo localmente | " .. os.date("%H:%M:%S")); return true end
    Save.mensagem("Erro ao salvar: " .. tostring(err):sub(1,100))
    return false
end
function Save.solicitar()
    if not Save.pronto or not Save.disponivel or Save.pendente then return end
    Save.pendente = true
    task.delay(0.25, function()
        Save.pendente = false
        if Save.label and Save.label.Parent then Save.gravar() end
    end)
end
function Save.carregar()
    if not Save.disponivel then Save.mensagem("Save indisponivel: sem acesso a arquivos locais"); return end
    if type(isfile) == "function" then
        local ok, existe = pcall(isfile, Save.arquivo)
        if ok and not existe then Save.mensagem("Novo perfil | configure uma vez"); return end
    end
    local ok, raw = pcall(readfile, Save.arquivo)
    if not ok then Save.mensagem("Nenhum save local legivel"); return end
    if type(raw) ~= "string" or #raw > 4000000 then Save.mensagem("Save invalido"); return end
    local decodificado, dados = pcall(function() return Save.http:JSONDecode(raw) end)
    if not decodificado or type(dados) ~= "table" or dados.versao ~= 1 then
        Save.mensagem("Save invalido | configure novamente"); return
    end
    if type(dados.config) == "table" then
        for k, v in pairs(Config) do
            local salvo = dados.config[k]
            if k ~= "FarmAtivo" and type(v) == "boolean" and type(salvo) == "boolean" then Config[k] = salvo end
        end
        -- Quantidade manual removida na V58.
    end
    if type(dados.config)=="table" then
        if type(dados.config.UITheme)=="string" then Config.UITheme=dados.config.UITheme:sub(1,25) end
        if Save.numero(dados.config.UISize,70,115) then Config.UISize=dados.config.UISize end
        if Save.numero(dados.config.GuardTimeout,25,120) then Config.GuardTimeout=dados.config.GuardTimeout end
        if type(dados.config.XPTarget)=="string" then Config.XPTarget=dados.config.XPTarget:sub(1,70) end
        if Save.numero(dados.config.PotionThreshold,10,70) then Config.PotionThreshold=dados.config.PotionThreshold end
        if Save.numero(dados.config.HealDead,1,6) then Config.HealDead=math.floor(dados.config.HealDead) end
    end
    -- Migracao unica: o usuario solicitou aprendizado autonomo.
    if dados.learnRev ~= 52 then
        Config.AutoLearnMoves=true; Config.LearnReplace=true; Config.LearnSkipUnsafe=true
    end
    -- Novas funcoes experimentais de mochila exigem ativacao a cada sessao.
    Config.SmartPotion=false; Config.SmartRevive=false
    if dados.estrategiaRev ~= 28 then Config.TrocaEstrategica = true; Config.AutoTroca = true; Config.AtaqueEstrategico = true end
    Config.FarmAtivo = false
    Config.FarmNPC = false
    if type(dados.config)=="table" and Save.numero(dados.config.HealIntervalo,0.25,720) then Config.HealIntervalo=dados.config.HealIntervalo end
    Save.healProfiles=type(dados.healProfiles)=="table" and dados.healProfiles or {}
    local catalogo = table.clone(Save.catalogoOriginal)
    if type(dados.nomesExtras) == "table" then
        for _, nome in ipairs(dados.nomesExtras) do
            if type(nome) == "string" and #nome <= 70 then
                local chave = Captura.normalizar(nome)
                if chave ~= "" and not catalogo[chave] then catalogo[chave] = nome; table.insert(Captura.nomes,nome) end
            end
        end
        table.sort(Captura.nomes,function(a,b) return a:lower()<b:lower() end)
    end
    -- A lista anterior era de ALVOS, nao de capturados. Nao converter automaticamente.
    if dados.capturaRev ~= 58 then Config.AutoCaptura=false end
    if type(dados.capturados) == "table" then
        for _, nome in ipairs(dados.capturados) do
            if type(nome) == "string" then
                local chave = Captura.normalizar(nome)
                if catalogo[chave] then Captura.selecionados[chave] = catalogo[chave] end
            end
        end
    end
    local n = 0
    if type(dados.pontos) == "table" then
        for chave, salvo in pairs(dados.pontos) do
            local pt = Pontos[chave]
            if pt and type(salvo) == "table" and Save.numero(salvo.rx,0,1) and Save.numero(salvo.ry,0,1) then
                pt.rx, pt.ry = salvo.rx, salvo.ry
                local cor = salvo.cor
                if type(cor) == "table" and Save.numero(cor[1],0,1) and Save.numero(cor[2],0,1) and Save.numero(cor[3],0,1) then pt.cor = Color3.new(cor[1],cor[2],cor[3]) end
                pt.caminho = type(salvo.caminho) == "string" and salvo.caminho or nil
                pt.classe = type(salvo.classe) == "string" and salvo.classe or nil
                pt.nomeInst = type(salvo.nomeInst) == "string" and salvo.nomeInst or nil
                pt.inst = nil
                pt.assinaturaControle = Save.assinaturas(salvo.assinaturaControle)
                n += 1
            end
        end
    end
    if dados.aba == "Farm" or dados.aba == "Calibracao" or dados.aba == "Equipe" or dados.aba == "Captura" or dados.aba == "Cura" or dados.aba == "IA" or dados.aba == "Visual" then Save.aba = dados.aba end
    Save.somenteSelecionados = dados.somenteSelecionados == true
    Save.mensagem("Save carregado | " .. n .. " pontos")
end
Save.catalogoOriginal = {}
for _, nome in ipairs(Captura.nomes) do Save.catalogoOriginal[Captura.normalizar(nome)] = nome end
Save.carregar()

local statusAtual = Save.status

local emBatalhaConfirmada = false
local ultimoSinalBatalha = 0
local TEMPO_SAIDA_BATALHA = 2.2

-- =====================================================================
-- PALETA DE CORES & UTILITÁRIOS DE ANIMAÇÃO (TWEEN)
-- =====================================================================
local Tema = {
    BgPrincipal   = Color3.fromRGB(13, 17, 23),
    BgHeader      = Color3.fromRGB(20, 26, 35),
    BgCard        = Color3.fromRGB(25, 32, 43),
    BgCardHover   = Color3.fromRGB(34, 43, 57),
    BordaSutil    = Color3.fromRGB(46, 57, 73),
    AcentoPrim    = Color3.fromRGB(77, 145, 255),
    AcentoSec     = Color3.fromRGB(99, 126, 185),
    VerdeAtivo    = Color3.fromRGB(34, 185, 110),
    VermelhoZero  = Color3.fromRGB(215, 68, 78),
    TextoClaro    = Color3.fromRGB(240, 244, 252),
    TextoSec      = Color3.fromRGB(145, 155, 175),
    StatusAlerta  = Color3.fromRGB(255, 210, 85),
}

-- V49: all visual preferences are independent of battle settings.
Save.visual = {base=table.clone(Tema),refresh={},names={"Midnight","Natal","Halloween","Cyberpunk","Oceano","Sakura","Esmeralda","Vulcao"}}
function Save.visual.effective(name,automatic,month)
    if automatic and month==12 then return "Natal" end
    if automatic and month==10 then return "Halloween" end
    return table.find(Save.visual.names,name) and name or "Midnight"
end
function Save.visual.scale(w,h,percent)
    return math.max(.25,math.min(percent/100,(w-24)/406,(h-32)/590))
end
local function tween(obj, tempo, props, estilo, direcao)
    local info = TweenInfo.new(
        tempo,
        estilo or Enum.EasingStyle.Quint,
        direcao or Enum.EasingDirection.Out
    )
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

-- =====================================================================
-- CONSTRUÇÃO DA INTERFACE + ANIMAÇÃO DE ENTRADA KAYQUE-SCRIPTS
-- =====================================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AutoFarmMenuUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = PlayerGui

local IntroContainer = Instance.new("Frame")
IntroContainer.Name = "KayqueIntro"
IntroContainer.Size = UDim2.new(0, 360, 0, 125)
IntroContainer.Position = UDim2.new(0.5, 0, 0.5, 0)
IntroContainer.AnchorPoint = Vector2.new(0.5, 0.5)
IntroContainer.BackgroundColor3 = Color3.fromRGB(11, 13, 18)
IntroContainer.BackgroundTransparency = 1
IntroContainer.BorderSizePixel = 0
IntroContainer.ZIndex = 2000
IntroContainer.Parent = ScreenGui

local IntroScale = Instance.new("UIScale")
IntroScale.Scale = 0.82
IntroScale.Parent = IntroContainer

local IntroCorner = Instance.new("UICorner")
IntroCorner.CornerRadius = UDim.new(0, 14)
IntroCorner.Parent = IntroContainer

local IntroStroke = Instance.new("UIStroke")
IntroStroke.Color = Tema.AcentoPrim
IntroStroke.Thickness = 1.6
IntroStroke.Transparency = 1
IntroStroke.Parent = IntroContainer

local IntroStrokeGrad = Instance.new("UIGradient")
IntroStrokeGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Tema.AcentoPrim),
    ColorSequenceKeypoint.new(0.5, Tema.AcentoSec),
    ColorSequenceKeypoint.new(1, Tema.AcentoPrim)
})
IntroStrokeGrad.Parent = IntroStroke

local IntroTitle = Instance.new("TextLabel")
IntroTitle.Size = UDim2.new(1, -24, 0, 44)
IntroTitle.Position = UDim2.new(0, 12, 0, 20)
IntroTitle.BackgroundTransparency = 1
IntroTitle.Text = ""
IntroTitle.TextColor3 = Tema.TextoClaro
IntroTitle.Font = Enum.Font.GothamBlack
IntroTitle.TextSize = 26
IntroTitle.TextTransparency = 1
IntroTitle.ZIndex = 2001
IntroTitle.Parent = IntroContainer

local IntroTitleGrad = Instance.new("UIGradient")
IntroTitleGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.55, Color3.fromRGB(150, 205, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 160, 255))
})
IntroTitleGrad.Parent = IntroTitle

local IntroSub = Instance.new("TextLabel")
IntroSub.Size = UDim2.new(1, -24, 0, 20)
IntroSub.Position = UDim2.new(0, 12, 0, 64)
IntroSub.BackgroundTransparency = 1
IntroSub.Text = "POKEMON AUTO FARM  |  CALIBRADOR VISUAL"
IntroSub.TextColor3 = Tema.TextoSec
IntroSub.Font = Enum.Font.GothamSemibold
IntroSub.TextSize = 10
IntroSub.TextTransparency = 1
IntroSub.ZIndex = 2001
IntroSub.Parent = IntroContainer

local IntroBarBg = Instance.new("Frame")
IntroBarBg.Size = UDim2.new(0.76, 0, 0, 4)
IntroBarBg.Position = UDim2.new(0.12, 0, 0, 96)
IntroBarBg.BackgroundColor3 = Color3.fromRGB(28, 33, 45)
IntroBarBg.BackgroundTransparency = 1
IntroBarBg.BorderSizePixel = 0
IntroBarBg.ZIndex = 2001
IntroBarBg.Parent = IntroContainer

local IntroBarBgCorner = Instance.new("UICorner")
IntroBarBgCorner.CornerRadius = UDim.new(1, 0)
IntroBarBgCorner.Parent = IntroBarBg

local IntroBarFill = Instance.new("Frame")
IntroBarFill.Size = UDim2.new(0, 0, 1, 0)
IntroBarFill.BackgroundColor3 = Tema.AcentoPrim
IntroBarFill.BorderSizePixel = 0
IntroBarFill.ZIndex = 2002
IntroBarFill.Parent = IntroBarBg

local IntroBarFillCorner = Instance.new("UICorner")
IntroBarFillCorner.CornerRadius = UDim.new(1, 0)
IntroBarFillCorner.Parent = IntroBarFill

local IntroBarGrad = Instance.new("UIGradient")
IntroBarGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Tema.AcentoPrim),
    ColorSequenceKeypoint.new(1, Tema.AcentoSec)
})
IntroBarGrad.Parent = IntroBarFill

-- =====================================================================
-- JANELA PRINCIPAL DO HUB
-- =====================================================================
local LARGURA_HUB = 406
local ALTURA_HUB = 590

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, LARGURA_HUB, 0, ALTURA_HUB)
MainFrame.Position = UDim2.new(0, -400, 0.5, -math.floor(ALTURA_HUB / 2))
MainFrame.BackgroundColor3 = Tema.BgPrincipal
MainFrame.BackgroundTransparency = 0
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

local MainScale = Instance.new("UIScale")
MainScale.Scale = 0.92
MainScale.Parent = MainFrame

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Tema.BordaSutil
MainStroke.Thickness = 1.2
MainStroke.Parent = MainFrame

local MainStrokeGrad = Instance.new("UIGradient")
MainStrokeGrad.Rotation = 45
MainStrokeGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Tema.AcentoPrim),
    ColorSequenceKeypoint.new(0.5, Tema.BordaSutil),
    ColorSequenceKeypoint.new(1, Tema.AcentoSec)
})
MainStrokeGrad.Parent = MainStroke

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 44)
Header.BackgroundColor3 = Tema.BgHeader
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 10)
HeaderCorner.Parent = Header

local HeaderAccentLine = Instance.new("Frame")
HeaderAccentLine.Size = UDim2.new(1, 0, 0, 2)
HeaderAccentLine.Position = UDim2.new(0, 0, 1, -2)
HeaderAccentLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
HeaderAccentLine.BorderSizePixel = 0
HeaderAccentLine.Parent = Header

local HeaderLineGrad = Instance.new("UIGradient")
HeaderLineGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Tema.AcentoPrim),
    ColorSequenceKeypoint.new(0.5, Tema.AcentoSec),
    ColorSequenceKeypoint.new(1, Tema.AcentoPrim)
})
HeaderLineGrad.Parent = HeaderAccentLine

local BrandDot = Instance.new("Frame")
BrandDot.Size = UDim2.new(0, 8, 0, 8)
BrandDot.Position = UDim2.new(0, 12, 0, 12)
BrandDot.BackgroundColor3 = Tema.AcentoPrim
BrandDot.BorderSizePixel = 0
BrandDot.Parent = Header

local BrandDotCorner = Instance.new("UICorner")
BrandDotCorner.CornerRadius = UDim.new(1, 0)
BrandDotCorner.Parent = BrandDot

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -60, 0, 18)
TitleLabel.Position = UDim2.new(0, 26, 0, 6)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "KAYQUE-SCRIPTS"
TitleLabel.TextColor3 = Tema.TextoClaro
TitleLabel.Font = Enum.Font.GothamBlack
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = Header

local SubTitleLabel = Instance.new("TextLabel")
SubTitleLabel.Size = UDim2.new(1, -60, 0, 14)
SubTitleLabel.Position = UDim2.new(0, 26, 0, 23)
SubTitleLabel.BackgroundTransparency = 1
SubTitleLabel.Text = "V67  /  Portas e Tunel  •  TAB"
SubTitleLabel.TextColor3 = Tema.TextoSec
SubTitleLabel.Font = Enum.Font.Gotham
SubTitleLabel.TextSize = 10
SubTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
SubTitleLabel.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 24)
MinBtn.Position = UDim2.new(1, -35, 0.5, -12)
MinBtn.BackgroundColor3 = Tema.BgCard
MinBtn.Text = "-"
MinBtn.TextColor3 = Tema.TextoClaro
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.AutoButtonColor = false
MinBtn.BorderSizePixel = 0
MinBtn.Parent = Header

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 6)
MinCorner.Parent = MinBtn

local MinStroke = Instance.new("UIStroke")
MinStroke.Color = Tema.BordaSutil
MinStroke.Thickness = 1
MinStroke.Parent = MinBtn

MinBtn.MouseEnter:Connect(function()
    tween(MinBtn, 0.15, { BackgroundColor3 = Tema.BgCardHover })
end)
MinBtn.MouseLeave:Connect(function()
    tween(MinBtn, 0.15, { BackgroundColor3 = Tema.BgCard })
end)

local MiraFrame = Instance.new("Frame")
MiraFrame.Size = UDim2.new(0, 18, 0, 18)
MiraFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MiraFrame.BackgroundColor3 = Color3.fromRGB(255, 210, 40)
MiraFrame.BackgroundTransparency = 0.35
MiraFrame.Visible = false
MiraFrame.ZIndex = 1000
MiraFrame.Parent = ScreenGui

local MiraCorner = Instance.new("UICorner")
MiraCorner.CornerRadius = UDim.new(1, 0)
MiraCorner.Parent = MiraFrame

local MiraStroke = Instance.new("UIStroke")
MiraStroke.Color = Color3.fromRGB(255, 255, 255)
MiraStroke.Thickness = 2
MiraStroke.Parent = MiraFrame

-- Abas independentes com rolagem automática.
local TabBar = Instance.new("Frame")
TabBar.Name = "TabBar"
TabBar.Size = UDim2.new(1,-20,0,34)
TabBar.Position = UDim2.new(0,10,0,52)
TabBar.BackgroundTransparency = 1
TabBar.Parent = MainFrame
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0,6)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = TabBar
local Pages, TabButtons = {}, {}
local function selecionarAba(nome)
    Save.aba = nome
    Save.solicitar()
    for chave, page in pairs(Pages) do
        page.Visible = chave == nome
        local btn = TabButtons[chave]
        btn.BackgroundColor3 = chave == nome and Tema.AcentoPrim or Tema.BgCard
        btn.TextColor3 = chave == nome and Color3.new(1,1,1) or Tema.TextoSec
    end
end
for i, nome in ipairs({"Farm", "Calibracao", "Equipe", "Captura", "Cura", "IA", "Visual"}) do
    local btn = Instance.new("TextButton")
    btn.Name = nome
    btn.LayoutOrder = i
    btn.Size = UDim2.new(1/7,-5.2,1,0)
    btn.Text = nome == "Calibracao" and "Batalha" or nome
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 11
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Parent = TabBar
    local corner = Instance.new("UICorner",btn)
    corner.CornerRadius = UDim.new(0,7)
    TabButtons[nome] = btn
    local page = Instance.new("ScrollingFrame")
    page.Name = nome .. "Page"
    page.Size = UDim2.new(1,-20,1,-142)
    page.Position = UDim2.new(0,10,0,94)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Tema.BordaSutil
    page.CanvasSize = UDim2.fromOffset(0,0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.ScrollingDirection = Enum.ScrollingDirection.Y
    page.Parent = MainFrame
    local layout = Instance.new("UIListLayout",page)
    layout.Padding = UDim.new(0,6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    local pad = Instance.new("UIPadding",page)
    pad.PaddingRight = UDim.new(0,6)
    pad.PaddingBottom = UDim.new(0,8)
    Pages[nome] = page
    btn.Activated:Connect(function() selecionarAba(nome) end)
end
local Content = Pages.Farm
local function legenda(parent, ordem, texto, altura)
    local lbl = Instance.new("TextLabel")
    lbl.LayoutOrder = ordem
    lbl.Size = UDim2.new(1,0,0,altura or 32)
    lbl.BackgroundTransparency = 1
    lbl.Text = texto
    lbl.TextColor3 = Tema.TextoSec
    lbl.TextSize = 12
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextWrapped = true
    lbl.Parent = parent
    return lbl
end
legenda(Content,0,"CONTROLES DE SESSÃO",24)
Save.label = legenda(Content,20,Save.status,38)
local saveBtn = Instance.new("TextButton")
saveBtn.LayoutOrder = 21
saveBtn.Size = UDim2.new(1,0,0,32)
saveBtn.BackgroundColor3 = Tema.BgCard
saveBtn.TextColor3 = Tema.TextoClaro
saveBtn.Text = "Salvar configuracoes agora"
saveBtn.Font = Enum.Font.GothamSemibold
saveBtn.TextSize = 12
saveBtn.BorderSizePixel = 0
saveBtn.Parent = Content
Instance.new("UICorner",saveBtn).CornerRadius = UDim.new(0,7)
saveBtn.Activated:Connect(function() Save.gravar() end)
legenda(Pages.Calibracao,0,"Golpes e Fight: reconhecimento automatico da interface. Nenhuma calibracao de batalha.",38)
legenda(Pages.Equipe,0,"Troca nativa: slots e confirmacao reconhecidos sem calibrar.",52)
local contadorEquipe = legenda(Pages.Equipe,1,"Trocas observadas na sessão: 0",26)
local labelSlots = legenda(Pages.Equipe,2,"Slots: aguardando leitura",34)
atualizarEquipeUI = function(estados)
    contadorEquipe.Text = "Trocas observadas na sessão: " .. tostring(trocasConfirmadas)
    if estados then
        local partes = {}
        for i=1,6 do table.insert(partes, i .. ": " .. (estados[i] or "?")) end
        labelSlots.Text = table.concat(partes,"   ")
    end
end
selecionarAba(Save.aba)

local StatusCard = Instance.new("Frame")
StatusCard.LayoutOrder = 99
StatusCard.Size = UDim2.new(1, -20, 0, 30)
StatusCard.Position = UDim2.new(0, 10, 1, -40)
StatusCard.BackgroundColor3 = Tema.BgHeader
StatusCard.BorderSizePixel = 0
StatusCard.Parent = MainFrame

local StatusCorner = Instance.new("UICorner")
StatusCorner.CornerRadius = UDim.new(0, 6)
StatusCorner.Parent = StatusCard

local StatusStroke = Instance.new("UIStroke")
StatusStroke.Color = Tema.BordaSutil
StatusStroke.Thickness = 1
StatusStroke.Parent = StatusCard

local StatusDot = Instance.new("Frame")
StatusDot.Size = UDim2.new(0, 6, 0, 6)
StatusDot.Position = UDim2.new(0, 9, 0.5, -3)
StatusDot.BackgroundColor3 = Tema.StatusAlerta
StatusDot.BorderSizePixel = 0
StatusDot.Parent = StatusCard

local StatusDotCorner = Instance.new("UICorner")
StatusDotCorner.CornerRadius = UDim.new(1, 0)
StatusDotCorner.Parent = StatusDot

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -24, 1, 0)
StatusLabel.Position = UDim2.new(0, 20, 0, 0)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = statusAtual
StatusLabel.TextColor3 = Tema.StatusAlerta
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextSize = 11
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.TextTruncate = Enum.TextTruncate.AtEnd
StatusLabel.Parent = StatusCard

local function atualizarStatus(texto)
    statusAtual = texto
    StatusLabel.Text = texto
    if Config.FarmAtivo then
        StatusDot.BackgroundColor3 = Tema.VerdeAtivo
        StatusLabel.TextColor3 = Color3.fromRGB(165, 245, 195)
    else
        StatusDot.BackgroundColor3 = Tema.StatusAlerta
        StatusLabel.TextColor3 = Tema.StatusAlerta
    end
end

-- =====================================================================
-- EXECUÇÃO DA ANIMAÇÃO DE ENTRADA "KAYQUE-SCRIPTS"
-- =====================================================================
task.spawn(function()
    tween(IntroContainer, 0.45, { BackgroundTransparency = 0.05 })
    tween(IntroScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    tween(IntroStroke, 0.45, { Transparency = 0.1 })
    tween(IntroTitle, 0.35, { TextTransparency = 0 })
    tween(IntroSub, 0.45, { TextTransparency = 0 })
    tween(IntroBarBg, 0.35, { BackgroundTransparency = 0 })

    task.spawn(function()
        while IntroContainer and IntroContainer.Parent do
            IntroStrokeGrad.Rotation = (IntroStrokeGrad.Rotation + 4) % 360
            task.wait(0.02)
        end
    end)

    local nomeMarca = "Kayque-scripts"
    for i = 1, #nomeMarca do
        IntroTitle.Text = string.sub(nomeMarca, 1, i)
        task.wait(0.035)
    end

    tween(IntroBarFill, 0.65, { Size = UDim2.new(1, 0, 1, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    task.wait(0.75)

    tween(IntroTitle, 0.3, { TextTransparency = 1 })
    tween(IntroSub, 0.3, { TextTransparency = 1 })
    tween(IntroBarBg, 0.3, { BackgroundTransparency = 1 })
    tween(IntroBarFill, 0.3, { BackgroundTransparency = 1 })
    tween(IntroStroke, 0.35, { Transparency = 1 })
    tween(IntroScale, 0.35, { Scale = 0.9 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    local fadeOut = tween(IntroContainer, 0.35, { BackgroundTransparency = 1 })
    fadeOut.Completed:Wait()
    IntroContainer:Destroy()

    MainFrame.Visible = true
    local vp=Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
    MainScale.Scale=Save.visual.scale(vp.X,vp.Y,Config.UISize)
    MainFrame.Position=UDim2.fromOffset(12,math.max(8,math.floor((vp.Y-ALTURA_HUB*MainScale.Scale)/2)))
end)

-- =====================================================================
-- IDENTIFICAÇÃO SEGURA, TRAVA ANTI-RUN, VERIFICAÇÃO DE 0 PP E CLIQUE
-- =====================================================================
local function estaVisivel(guiObj)
    local atual = guiObj
    while atual and atual ~= PlayerGui do
        if atual:IsA("GuiObject") and not atual.Visible then
            return false
        end
        if atual:IsA("LayerCollector") and not atual.Enabled then return false end
        atual = atual.Parent
    end
    return atual == PlayerGui
end

local function contemTextoRun(obj)
    if not obj then return false end
    if (obj:IsA("TextLabel") or obj:IsA("TextButton")) then
        local t = string.lower(obj.Text)
        if t == "run" or t == "flee" or t == "fugir" then
            return true
        end
    end
    if obj:IsA("GuiButton") then
        for _, desc in ipairs(obj:GetDescendants()) do
            if (desc:IsA("TextLabel") or desc:IsA("TextButton"))
                and estaVisivel(desc) and desc.TextTransparency < 1 then
                local t = string.lower(desc.Text)
                if t == "run" or t == "flee" or t == "fugir" then
                    return true
                end
            end
        end
    end
    return false
end

local function textoIndicaZeroPP(txt)
    if not txt or txt == "" then return false end
    local low = string.lower(txt)
    if string.match(low, "^%s*0%s*/%s*%d+")
        or string.match(low, "[^%d]0%s*/%s*%d+")
        or string.match(low, "pp%s*[:%-]?%s*0[^%d]")
        or string.match(low, "pp%s*[:%-]?%s*0$") then
        return true
    end
    return false
end

local function containerSemPP(guiObj)
    if not guiObj then return false end

    local card = guiObj
    for _ = 1, 3 do
        local pai = card.Parent
        if not pai or pai == PlayerGui or pai:IsA("ScreenGui") then
            break
        end
        local qtdBotoes = 0
        for _, filho in ipairs(pai:GetChildren()) do
            if filho:IsA("TextButton") or filho:IsA("ImageButton") then
                qtdBotoes = qtdBotoes + 1
            end
        end
        local qtdFracoes = 0
        for _, item in ipairs(pai:GetDescendants()) do
            if (item:IsA("TextLabel") or item:IsA("TextButton")) and estaVisivel(item)
                and item.TextTransparency < 1 and item.Text:match("%d+%s*/%s*%d+") then
                qtdFracoes += 1
            end
        end
        if qtdBotoes > 1 or qtdFracoes > 1 then
            break
        end
        card = pai
    end

    if (card:IsA("TextLabel") or card:IsA("TextButton")) and textoIndicaZeroPP(card.Text) then
        return true
    end

    for _, desc in ipairs(card:GetDescendants()) do
        if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and estaVisivel(desc) and desc.TextTransparency < 1 then
            if textoIndicaZeroPP(desc.Text) then
                return true
            end
        end
    end

    return false
end

local function coresProximas(c1, c2, tolerancia)
    if not c1 or not c2 then return false end
    tolerancia = tolerancia or 38
    local dr = math.abs((c1.R - c2.R) * 255)
    local dg = math.abs((c1.G - c2.G) * 255)
    local db = math.abs((c1.B - c2.B) * 255)
    return dr <= tolerancia and dg <= tolerancia and db <= tolerancia
end

local function extrairCorElemento(guiObj)
    if not guiObj then return Color3.fromRGB(120, 120, 120) end
    if guiObj:IsA("ImageLabel") or guiObj:IsA("ImageButton") then
        return guiObj.ImageColor3
    end
    if guiObj:IsA("GuiObject") then
        return guiObj.BackgroundColor3
    end
    return Color3.fromRGB(120, 120, 120)
end

local function paraCoordGui(xJanela, yJanela)
    local inset = GuiService:GetGuiInset()
    return xJanela, yJanela - inset.Y
end

local function detectarGuiNoPonto(xJanela, yJanela)
    local gx, gy = paraCoordGui(xJanela, yJanela)
    local objetos = PlayerGui:GetGuiObjectsAtPosition(gx, gy)
    local melhorGui = nil
    local botaoDireto = nil

    for _, obj in ipairs(objetos) do
        if not obj:IsDescendantOf(ScreenGui) and estaVisivel(obj) then
            if not contemTextoRun(obj) then
                if obj:IsA("TextButton") or obj:IsA("ImageButton") then
                    botaoDireto = obj
                    break
                end
                if not melhorGui and obj:IsA("GuiObject") and obj.BackgroundTransparency < 1 then
                    melhorGui = obj
                end
            end
        end
    end

    local escolhido = botaoDireto or melhorGui
    return escolhido, extrairCorElemento(escolhido)
end

-- Visual identity for a battle control, separate from the main Fight button.
local function assinaturaControle(x, y)
    local gx, gy = paraCoordGui(x, y)
    local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
    local lista = {}
    local vistos = {}
    for _, obj in ipairs(PlayerGui:GetGuiObjectsAtPosition(gx, gy)) do
        local atual = obj
        while atual and atual:IsA("GuiObject") do
            if not vistos[atual] and not atual:IsDescendantOf(ScreenGui) and estaVisivel(atual) then
                vistos[atual] = true
                local w = atual.AbsoluteSize.X / math.max(1,vp.X)
                local h = atual.AbsoluteSize.Y / math.max(1,vp.Y)
                if w >= 0.08 and w <= 0.43 and h >= 0.035 and h <= 0.21 then
                    if (atual:IsA("ImageButton") or atual:IsA("ImageLabel")) and atual.Image ~= "" and atual.ImageTransparency < 0.95 then
                        local c = atual.ImageColor3
                        local sig = atual.ClassName .. "|" .. atual:GetFullName() .. "|" .. atual.Image
                            .. "|" .. tostring(atual.ImageRectOffset) .. "|" .. tostring(atual.ImageRectSize)
                            .. "|" .. tostring(c)
                        lista[sig] = atual
                    end
                    if atual:IsA("TextButton") and atual.Text ~= "" and atual.TextTransparency < 1 then
                        local sig = atual:GetFullName() .. "|texto:" .. string.lower(atual.Text)
                        lista[sig] = atual
                    end
                end
            end
            atual = atual.Parent
        end
    end
    return lista
end

local function alvoAssinatura(pt, x, y)
    if not pt.assinaturaControle then return nil end
    local atual = assinaturaControle(x,y)
    for sig in pairs(pt.assinaturaControle) do
        if atual[sig] then return atual[sig] end
    end
    return nil
end

function PP.ler(chave)
    local pt=Pontos[chave]
    if not pt or not pt.rx or not pt.ry then return nil,nil end
    local vp=Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
    local gx,gy=paraCoordGui(math.floor(pt.rx*vp.X),math.floor(pt.ry*vp.Y))
    local vistos={}
    for _,obj in ipairs(PlayerGui:GetGuiObjectsAtPosition(gx,gy)) do
        local card=obj
        for _=1,5 do
            if not card or not card:IsA("GuiObject") or card:IsDescendantOf(ScreenGui) or not estaVisivel(card) then break end
            if card.AbsoluteSize.X>vp.X*0.43 or card.AbsoluteSize.Y>vp.Y*0.21 then break end
            if not vistos[card] then
                vistos[card]=true
                local itens=card:GetDescendants()
                table.insert(itens,card)
                local direto,fracoes,temPP={}, {}, false
                for _,item in ipairs(itens) do
                    if (item:IsA("TextLabel") or item:IsA("TextButton")) and estaVisivel(item) and item.TextTransparency<1 then
                        local t=item.Text:lower():gsub("<[^>]+>","")
                        local a,b=t:match("%f[%a]pp%f[%A]%s*[:%-]?%s*(%d+)%s*/%s*(%d+)")
                        if a and b then
                            a,b=PP.parse(a.."/"..b)
                            if a then table.insert(direto,{a,b}) end
                        elseif t:match("^%s*pp%s*[:%-]?%s*$") then
                            temPP=true
                        else
                            a,b=PP.parse(t)
                            if a then table.insert(fracoes,{a,b}) end
                        end
                    end
                end
                if #direto==1 then return direto[1][1],direto[1][2] end
                if #direto>1 then break end
                if temPP and #fracoes==1 then return fracoes[1][1],fracoes[1][2] end
            end
            card=card.Parent
        end
    end
    return nil,nil
end
function PP.sincronizar(visiveis)
    local leituras={}
    local mudou=false
    for _,chave in ipairs(OrdemGolpesCalibrados) do
        if visiveis[chave] then
            local a,b=PP.ler(chave)
            if a~=nil then
                leituras[chave]={atual=a,maximo=b,fonte="Tela"}
                local ant=PP.ativo and PP.slots[PP.ativo][chave]
                if PP.ativo and (not ant or ant.atual~=a or ant.maximo~=b or ant.fonte~="Tela") then
                    PP.registrar(PP.ativo,chave,a,b,"Tela")
                    mudou=true
                end
            end
        end
    end
    if mudou then Save.solicitar(); PP.atualizar(false) end
    return leituras
end

-- V17: um unico clique fisico por acao; nunca dispara sinais em duplicidade.
local function capturaLiberada()
    return Config.AutoCaptura and not Config.FarmNPC
end
function Captura.modoRun()
    return capturaLiberada() and Config.CapturaRun
end

local function ehMochila(obj)
    if not obj then return false end
    local function nomeBag(txt)
        local t = string.lower((txt:gsub("^%s*(.-)%s*$", "%1")))
        return t == "bag" or t == "mochila" or t == "backpack"
            or t == "bagbutton" or t == "btnbag" or t == "bagbtn"
    end
    local atual = obj
    while atual and atual:IsA("GuiObject") do
        if nomeBag(atual.Name) then return true end
        if (atual:IsA("TextLabel") or atual:IsA("TextButton")) and nomeBag(atual.Text) then return true end
        if atual:IsA("GuiButton") then
            for _, filho in ipairs(atual:GetDescendants()) do
                if estaVisivel(filho) and (filho:IsA("TextLabel") or filho:IsA("TextButton")) and nomeBag(filho.Text) then return true end
            end
            break
        end
        atual = atual.Parent
    end
    return false
end

local function bloquearMochila(x,y,inst,permitir)
    if permitir=="item" and Config.FarmAtivo and Config.AutoBatalha and (Config.SmartPotion or Config.SmartRevive) and inst and ehMochila(inst) then return false end
    if permitir==true and capturaLiberada() then return false end
    if ehMochila(inst) then return true end
    local gx,gy = paraCoordGui(x,y)
    for _,obj in ipairs(PlayerGui:GetGuiObjectsAtPosition(gx,gy)) do
        if not obj:IsDescendantOf(ScreenGui) and estaVisivel(obj) and ehMochila(obj) then return true end
    end
    return false
end

local function clicarCoordenadaJanela(xJanela, yJanela, instOpcional, permitirMochila)
    if not ScreenGui.Parent then return false end
    local runExplicit = permitirMochila == "run"
    local guiAlvo = detectarGuiNoPonto(xJanela, yJanela)
    if runExplicit then
        if not Captura.runAuthorized or not Captura.runAuthorized(instOpcional,xJanela,yJanela) then return false end
    elseif contemTextoRun(guiAlvo) or contemTextoRun(instOpcional) or (Captura.runAtPoint and Captura.runAtPoint(xJanela,yJanela)) then
        atualizarStatus("Bloqueado: evitou Run!")
        return false
    end
    if bloquearMochila(xJanela,yJanela,instOpcional,permitirMochila) then
        atualizarStatus("Mochila bloqueada")
        return false
    end
    VirtualInputManager:SendMouseMoveEvent(xJanela, yJanela, game)
    task.wait(0.04)
    if not ScreenGui.Parent or bloquearMochila(xJanela,yJanela,instOpcional,permitirMochila) then return false end
    if runExplicit and not Captura.runAuthorized(instOpcional,xJanela,yJanela) then return false end
    VirtualInputManager:SendMouseButtonEvent(xJanela, yJanela, 0, true, game, 1)
    task.wait(0.07)
    VirtualInputManager:SendMouseButtonEvent(xJanela, yJanela, 0, false, game, 1)
    return true
end

function Save.recuperarInstancia(pt, atual, cor)
    if not pt.inst and atual and pt.caminho and pt.classe and pt.nomeInst
        and atual:GetFullName() == pt.caminho and atual.ClassName == pt.classe
        and atual.Name == pt.nomeInst and pt.cor and coresProximas(cor,pt.cor,15) then
        pt.inst = atual
    end
end

local function clicarPontoCalibrado(chave)
    local pt = Pontos[chave]
    if not pt or not pt.rx or not pt.ry then
        return false
    end

    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local xJanela = math.floor(pt.rx * vp.X)
    local yJanela = math.floor(pt.ry * vp.Y)

    if (chave == "Bag" or chave == "Pokebola" or chave == "Use") and not capturaLiberada() then
        atualizarStatus("Captura desativada")
        return false
    end
    local atual, cor = detectarGuiNoPonto(xJanela, yJanela)
    Save.recuperarInstancia(pt, atual, cor)
    local direto = atual and pt.inst and (atual == pt.inst or
        (atual.ClassName == pt.inst.ClassName and atual.Name == pt.inst.Name
         and atual:GetFullName() == pt.caminho and coresProximas(cor,pt.cor,15)))
    local alvo = direto and atual or alvoAssinatura(pt,xJanela,yJanela)
    if not alvo then
        atualizarStatus("Alvo mudou: " .. pt.nome)
        return false
    end
    return clicarCoordenadaJanela(xJanela, yJanela, alvo, chave == "Bag")
end

local function clicarTextoFallback(palavraAlvo, correspondenciaExata, ignorarSeZeroPP)
    local pLow = string.lower(palavraAlvo)
    if pLow == "run" or pLow == "flee" then return false end
    if (pLow == "bag" or pLow == "pokeball" or pLow == "use") and not capturaLiberada() then return false end

    for _, desc in ipairs(PlayerGui:GetDescendants()) do
        if not desc:IsDescendantOf(ScreenGui) and estaVisivel(desc) then
            if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and desc.Text ~= ""
                and desc.TextTransparency < 1 and desc.AbsoluteSize.X > 0 and desc.AbsoluteSize.Y > 0 then
                local txt = string.lower(string.gsub(desc.Text, "^%s*(.-)%s*$", "%1"))
                local bateu = (correspondenciaExata and txt == pLow) or (not correspondenciaExata and string.find(txt, pLow, 1, true) ~= nil)
                if bateu then
                    if ignorarSeZeroPP and (textoIndicaZeroPP(desc.Text) or containerSemPP(desc)) then
                        continue
                    end

                    local screenPai = desc:FindFirstAncestorOfClass("ScreenGui")
                    local ignoraInset = screenPai and screenPai.IgnoreGuiInset or false
                    local inset = GuiService:GetGuiInset()

                    local pos = desc.AbsolutePosition
                    local tam = desc.AbsoluteSize
                    local cx = pos.X + (tam.X / 2)
                    local cy = pos.Y + (tam.Y / 2) + (ignoraInset and 0 or inset.Y)

                    if clicarCoordenadaJanela(cx, cy, desc, pLow == "bag") then return true end
                end
            end
        end
    end
    return false
end

-- Fight: usar texto exato quando disponivel; fallback para o ponto calibrado.
-- Nunca autoriza Bag nem remove as travas de clique.
local function localizarTextoBatalha(alvo)
    for _, obj in ipairs(PlayerGui:GetDescendants()) do
        if not obj:IsDescendantOf(ScreenGui) and estaVisivel(obj)
            and (obj:IsA("TextButton") or obj:IsA("TextLabel"))
            and obj.TextTransparency < 1 and obj.AbsoluteSize.X > 0 and obj.AbsoluteSize.Y > 0 then
            local txt = string.lower((obj.Text:gsub("^%s*(.-)%s*$", "%1")))
            if txt == alvo then return obj end
        end
    end
    return nil
end

local function clicarFight(obj)
    if obj and obj.Parent and estaVisivel(obj) then
        local screenPai = obj:FindFirstAncestorOfClass("ScreenGui")
        local inset = GuiService:GetGuiInset()
        local pos, tam = obj.AbsolutePosition, obj.AbsoluteSize
        local x = math.floor(pos.X + tam.X/2)
        local y = math.floor(pos.Y + tam.Y/2 + ((screenPai and screenPai.IgnoreGuiInset) and 0 or inset.Y))
        if clicarCoordenadaJanela(x, y, obj, false) then return true end
    end
    if Pontos.Fight.rx and clicarPontoCalibrado("Fight") then return true end
    atualizarStatus("Fight nao confirmado; recalibre Fight")
    return false
end

local function pontoVisivelNaTela(chave)
    local pt = Pontos[chave]
    if not pt or not pt.rx or not pt.ry then return false end

    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local xJanela = math.floor(pt.rx * vp.X)
    local yJanela = math.floor(pt.ry * vp.Y)

    local guiAtual, corAtual = detectarGuiNoPonto(xJanela, yJanela)
    Save.recuperarInstancia(pt, guiAtual, corAtual)
    if guiAtual and pt.inst and pt.inst.Parent and estaVisivel(pt.inst) and guiAtual == pt.inst then
        return true
    end
    local direto = guiAtual and pt.inst ~= nil and pt.caminho ~= nil
        and guiAtual.ClassName == pt.inst.ClassName
        and guiAtual:GetFullName() == pt.caminho
        and coresProximas(corAtual, pt.cor, 15)
    return direto == true or alvoAssinatura(pt,xJanela,yJanela) ~= nil
end

-- V20: estado observado da tela, sem presumir que clique significa ataque.
local ultimoFight = -math.huge
local ultimoAtaque = -math.huge
local function detectarMenuGolpes(textoTela)
    local temCancel = localizarTextoBatalha("cancel") ~= nil or pontoVisivelNaTela("MenuGolpes")
    local temPP = textoTela:match("pp%s*[:%-]?%s*%d+%s*/%s*%d+") ~= nil
    local qtdCalibrados = 0
    for _, chave in ipairs(OrdemGolpesCalibrados) do
        if pontoVisivelNaTela(chave) then qtdCalibrados += 1 end
    end
    -- Fight pode ficar visivel no centro mesmo com os quatro golpes abertos.
    return temCancel or temPP or qtdCalibrados > 0, qtdCalibrados > 0
end


-- PP pendente: nao desconta por clique nem por atraso. Primeiro aguarda a
-- transicao real do menu. Se a leitura estiver disponivel, ela substitui a estimativa.
function PP.iniciar(chave,valor)
    PP.pendente={slot=PP.ativo,chave=chave,antes=valor.atual,maximo=valor.maximo,
        inicio=os.clock(),fechado=0,viuFechar=false}
end
function PP.resolver(menu,party,sinal,agora,leituras,fightDisponivel)
    local p=PP.pendente
    if not p then return false end
    if p.slot~=PP.ativo then PP.pendente=nil; return false end
    local l=menu and leituras[p.chave]
    if l and l.atual<p.antes then
        PP.pendente=nil; PP.status="PP confirmado pela tela"; PP.atualizar(false)
        return false
    end
    if not menu then
        p.fechado+=1
        if p.fechado>=2 then p.viuFechar=true end
    else
        p.fechado=0
    end
    if party or not sinal or (menu and p.viuFechar) then
        if l then
            PP.status="PP sincronizado pela tela"
        elseif p.viuFechar and p.slot and not party then
            local v=PP.slots[p.slot][p.chave]
            if v then PP.registrar(p.slot,p.chave,math.max(0,p.antes-1),p.maximo,"Estimado"); Save.solicitar() end
            PP.status="PP estimado pela transicao do turno"
        elseif p.slot then
            PP.registrar(p.slot,p.chave,nil,nil,nil); Save.solicitar()
            PP.status="PP incerto: confira o slot"
        end
        PP.pendente=nil; PP.atualizar(false); return false
    end
    if agora-p.inicio>25 then
        if p.slot then PP.registrar(p.slot,p.chave,nil,nil,nil); Save.solicitar() end
        PP.pendente=nil; PP.status="PP incerto: tempo de resposta excedido"; PP.atualizar(false)
        return false
    end
    -- A tela dos golpes so reabre apos Fight; permita esse unico passo.
    if p.viuFechar and not menu and fightDisponivel and agora-p.inicio>=1.15 then
        return false
    end
    if agora-p.inicio>8 and not p.viuFechar then
        -- Sem resposta observada, nao presumir que o golpe foi gasto.
        PP.pendente=nil; PP.status="Clique sem confirmacao; PP mantido"; PP.atualizar(false)
        return false
    end
    return true
end


-- V25: reconhecimento dos controles de batalha SEM cor ou nome do golpe.
-- O layout de referencia foi observado na tela do Rebirth; nenhum remote e chamado.
local Auto = {cards={}, glyphs={}, words={}, failed={}, pending=nil, lastScan=0, cache=nil}
Auto.stats={seconds=0,encounters=0,ended=0,ppUsed=0,heals=0,recoveries=0,pauses=0,potions=0,revives=0}
Auto.guard={attempts=0,last=0}
Auto.partySnapshot=nil
Auto.healReason=nil
Auto.layout={{.447,.767},{.854,.767},{.447,.875},{.854,.875}}
function Auto.rect(o)
    local p,z=o.AbsolutePosition,o.AbsoluteSize
    local sg=o:FindFirstAncestorOfClass("ScreenGui")
    if sg and not sg.IgnoreGuiInset then p=p+GuiService:GetGuiInset() end
    return {o=o,x=p.X+z.X/2,y=p.Y+z.Y/2,w=z.X,h=z.Y}
end
function Auto.inGame(o)
    return o and o.Parent and not o:IsDescendantOf(ScreenGui) and estaVisivel(o)
end
function Auto.signature(o)
    if o.Image=="" then return nil end
    local r,z=o.ImageRectOffset,o.ImageRectSize
    return o.Image..":"..r.X..":"..r.Y..":"..z.X..":"..z.Y
end
function Auto.learn(g,word)
    local chars={}
    local ok=pcall(function() for _,c in utf8.codes(word) do chars[#chars+1]=utf8.char(c) end end)
    if not ok or #chars~=#g.items then return false end
    local pending={}
    for i,o in ipairs(g.items) do
        local k=Auto.signature(o)
        if not k or (pending[k] and pending[k]~=chars[i]) or (Auto.glyphs[k] and Auto.glyphs[k]~=chars[i]) then return false end
        pending[k]=chars[i]
    end
    for k,v in pairs(pending) do Auto.glyphs[k]=v end
    return true
end
function Auto.decode(g)
    local t={}
    for _,o in ipairs(g.items) do
        local c=Auto.glyphs[Auto.signature(o) or ""]
        if not c then return nil end
        t[#t+1]=c
    end
    return table.concat(t)
end
-- V26: leitura da interface nativa observada nos sete snapshots.
Auto.glyphs={
    ["rbxassetid://1753618137:261:899:106:101"]="A",
    ["rbxassetid://1753552436:0:105:103:101"]="Y",
    ["rbxassetid://1753552436:703:420:27:101"]=":",
    ["rbxassetid://1753552436:711:630:60:101"]="-",
    ["rbxassetid://1753618137:292:0:80:103"]="?",
    ["rbxassetid://1753551721:312:431:95:128"]="Q",
    ["rbxassetid://1753618137:248:264:92:103"]="U",
    ["rbxassetid://1753618137:376:0:68:103"]="f",
    ["rbxassetid://1753618137:695:134:82:103"]="3",
    ["rbxassetid://1753552436:685:0:145:101"]="W",
    ["rbxassetid://1753552436:429:105:80:101"]="k",
    ["rbxassetid://1753551721:106:564:95:105"]="O",
    ["rbxassetid://1753551721:206:431:49:129"]="j",
    ["rbxassetid://1753551721:514:431:119:105"]="%",
    ["rbxassetid://1753551721:637:431:86:105"]="0",
    ["rbxassetid://1753552436:0:0:80:101"]="L",
    ["rbxassetid://1753552436:0:525:131:101"]="w",
    ["rbxassetid://1753552436:135:525:83:101"]="x",
    ["rbxassetid://1753552436:201:0:89:101"]="N",
    ["rbxassetid://1753552436:221:420:121:101"]="m",
    ["rbxassetid://1753552436:222:525:73:101"]="z",
    ["rbxassetid://1753552436:266:105:77:101"]="b",
    ["rbxassetid://1753552436:294:0:90:101"]="P",
    ["rbxassetid://1753552436:346:420:78:101"]="n",
    ["rbxassetid://1753552436:347:105:78:101"]="h",
    ["rbxassetid://1753552436:388:0:92:101"]="R",
    ["rbxassetid://1753552436:428:420:57:101"]="r",
    ["rbxassetid://1753552436:484:0:87:101"]="T",
    ["rbxassetid://1753552436:775:630:27:101"]=".",
    ["rbxassetid://1753552436:84:0:113:101"]="M",
    ["rbxassetid://1753552436:874:420:87:101"]="v",
    ["rbxassetid://1753618137:0:264:90:103"]="G",
    ["rbxassetid://1753618137:0:501:76:103"]="e",
    ["rbxassetid://1753618137:0:899:79:101"]="2",
    ["rbxassetid://1753618137:83:899:91:101"]="4",
    ["rbxassetid://1753618137:155:264:89:103"]="S",
    ["rbxassetid://1753618137:344:264:79:103"]="d",
    ["rbxassetid://1753618137:371:899:90:101"]="B",
    ["rbxassetid://1753618137:427:264:40:103"]="l",
    ["rbxassetid://1753618137:448:0:37:103"]="i",
    ["rbxassetid://1753618137:465:899:90:101"]="D",
    ["rbxassetid://1753618137:559:899:81:101"]="E",
    ["rbxassetid://1753618137:566:371:59:103"]="t",
    ["rbxassetid://1753618137:644:899:81:101"]="F",
    ["rbxassetid://1753618137:714:635:70:103"]="c",
    ["rbxassetid://1753618137:720:371:78:126"]="p",
    ["rbxassetid://1753618137:725:501:78:127"]="g",
    ["rbxassetid://1753618137:729:899:89:101"]="H",
    ["rbxassetid://1753618137:781:134:82:103"]="5",
    ["rbxassetid://1753618137:788:635:79:103"]="s",
    ["rbxassetid://1753618137:807:501:87:127"]="y",
    ["rbxassetid://1753618137:80:501:80:103"]="o",
    ["rbxassetid://1753618137:836:766:68:101"]="/",
    ["rbxassetid://1753618137:867:134:82:103"]="C",
    ["rbxassetid://1753618137:871:635:78:103"]="u",
    ["rbxassetid://1753618137:884:371:77:103"]="a",
    ["rbxassetid://1753618137:908:766:50:101"]="1",
    ["rbxassetid://1753618137:94:264:57:103"]="J",
}
function Auto.visible(o)
    return o and o:IsA("GuiObject") and Auto.inGame(o) and o.AbsoluteSize.X>0 and o.AbsoluteSize.Y>0
end
function Auto.healthVisible(o)
    if not o or not o:IsA("GuiObject") or not Auto.inGame(o) then return false end
    local name=o:FindFirstChild("NameContainer")
    if not name then return false end
    for _,g in ipairs(name:GetDescendants()) do
        if g:IsA("ImageLabel") and tonumber(g.Name) and Auto.visible(g) and g.ImageTransparency<.99 then return true end
        if (g:IsA("TextLabel") or g:IsA("TextButton")) and Auto.visible(g) and g.TextTransparency<1 and g.Text~="" then return true end
    end
    return false
end
function Auto.nativeButton(o)
    if not Auto.visible(o) then return nil end
    local b=o:IsA("GuiButton") and o or o:FindFirstChild("Button")
    if b and b:IsA("GuiButton") and Auto.visible(b) and b.Active and b.Interactable then
        local r=Auto.rect(b)
        local vp=Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize
        if not vp or (r.x>0 and r.y>0 and r.x<vp.X and r.y<vp.Y) then return r end
    end
end
function Auto.read(root)
    if not root then return nil end
    if (root:IsA("TextLabel") or root:IsA("TextButton")) and Auto.visible(root) and root.TextTransparency<1 and root.Text~="" then return root.Text end
    local groups={}
    for _,o in ipairs(root:GetDescendants()) do
        if Auto.visible(o) then
            if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.TextTransparency<1 and o.Text~="" then return o.Text end
            if o:IsA("ImageLabel") and tonumber(o.Name) and o.ImageTransparency<.99 then
                local g=groups[o.Parent] or {}; groups[o.Parent]=g; g[#g+1]=o
            end
        end
    end
    local best=nil
    for _,g in pairs(groups) do
        table.sort(g,function(a,b) return tonumber(a.Name)<tonumber(b.Name) end)
        local chars={}; local valid=true
        for i,o in ipairs(g) do
            if tonumber(o.Name)~=i then valid=false; break end
            chars[i]=Auto.glyphs[Auto.signature(o) or ""] or "?"
        end
        if valid and (not best or #chars>#best) then best=table.concat(chars) end
    end
    return best
end
function Auto.numberPair(text)
    local a,b=tostring(text or ""):upper():gsub("%s",""):gsub("^PP",""):match("^([%d?]+)/([%d?]+)$")
    if not a then return nil,nil end
    -- Mesmo com maximo desconhecido, zero atual continua identificavel.
    local x,y=tonumber(a),tonumber(b)
    if x and y and (y<1 or x>y) then return nil,nil end
    return x,y
end
-- V28: regras de tipos padrao (geracao 6+). Nao presume dados do servidor.
Auto.typeChart={
 normal={weak="",resist="rock steel",immune="ghost"},
 fighting={weak="normal ice rock dark steel",resist="poison flying psychic bug fairy",immune="ghost"},
 flying={weak="fighting bug grass",resist="rock steel electric",immune=""},
 poison={weak="grass fairy",resist="poison ground rock ghost",immune="steel"},
 ground={weak="poison rock steel fire electric",resist="bug grass",immune="flying"},
 rock={weak="flying bug fire ice",resist="fighting ground steel",immune=""},
 bug={weak="grass psychic dark",resist="fighting flying poison ghost steel fire fairy",immune=""},
 ghost={weak="ghost psychic",resist="dark",immune="normal"},
 steel={weak="rock ice fairy",resist="steel fire water electric",immune=""},
 fire={weak="bug steel grass ice",resist="rock fire water dragon",immune=""},
 water={weak="ground rock fire",resist="water grass dragon",immune=""},
 grass={weak="ground rock water",resist="flying poison bug steel fire grass dragon",immune=""},
 electric={weak="flying water",resist="grass electric dragon",immune="ground"},
 psychic={weak="fighting poison",resist="steel psychic",immune="dark"},
 ice={weak="flying ground grass dragon",resist="steel fire water ice",immune=""},
 dragon={weak="dragon",resist="steel",immune="fairy"},
 dark={weak="ghost psychic",resist="fighting dark fairy",immune=""},
 fairy={weak="fighting dragon dark",resist="poison steel fire",immune=""},
}
function Auto.hasWord(words,word)
    return (" "..words.." "):find(" "..word.." ",1,true)~=nil
end
function Auto.multiplier(kind,def)
    local row=Auto.typeChart[kind]
    if not row or not def or #def==0 then return nil end
    local m=1
    for _,t in ipairs(def) do
        if not Auto.typeChart[t] then return nil end
        if Auto.hasWord(row.immune,t) then return 0 end
        if Auto.hasWord(row.weak,t) then m=m*2 elseif Auto.hasWord(row.resist,t) then m=m*.5 end
    end
    return m
end
function Auto.typeName(raw)
    local t=tostring(raw or ""):lower():gsub("%s","")
    if Auto.typeChart[t] then return t end
    if not t:find("?",1,true) or #t:gsub("%?","")<2 then return nil end
    local match=nil
    for name in pairs(Auto.typeChart) do
        if #name==#t then
            local ok=true
            for i=1,#t do local c=t:sub(i,i); if c~="?" and c~=name:sub(i,i) then ok=false; break end end
            if ok then if match then return nil end; match=name end
        end
    end
    return match
end
function Auto.types(root)
    local list,seen={},{}
    if not root then return nil end
    for _,o in ipairs(root:GetChildren()) do
        if o.Name=="TypeContainer" and Auto.inGame(o) then
            local t=Auto.typeName(Auto.read(o))
            if not t then return nil end
            if not seen[t] then list[#list+1]=t; seen[t]=true end
        end
    end
    if #list==0 or #list>2 then return nil end
    return list
end
function Auto.hpState(raw)
    local a=tostring(raw or ""):gsub("%s",""):match("^([%d?]+)/[%d?]+")
    if not a then return nil,nil end
    local n=tonumber(a)
    if n==0 then return "dead",0 end
    if (n and n>0) or a:find("[1-9]") then return "alive",n end
    return nil,nil
end
function Auto.hpFromGui(card,raw)
    local state,n=Auto.hpState(raw)
    if state then return state,n end
    local div=card and card:FindFirstChild("hpdiv")
    local box=div and (div:FindFirstChild("container") or div:FindFirstChild("RoundedFrame"))
    local fill=box and box:FindFirstChild("fill")
    if box and fill and Auto.visible(box) and fill:IsA("GuiObject") and estaVisivel(fill) then
        local width=fill.AbsoluteSize.X
        if width>0 then return "alive",nil end
        if width==0 then return "dead",0 end
    end
    return nil,nil
end
-- Tipos conhecidos da equipe registrada; demais aprendidos quando entram em campo.
Auto.knownTypes={greninja={"water","dark"},toxtricity={"electric","poison"},gardevoir={"psychic","fairy"},
    charizard={"fire","flying"},swampert={"water","ground"},breloom={"grass","fighting"}}
Auto.learnedTypes={}
function Auto.nameKey(name)
    if not name or name:find("?",1,true) then return nil end
    return (name:lower():gsub("[%s%p]",""))
end
function Auto.rememberTypes(name,types)
    local key=Auto.nameKey(name)
    if key and types then Auto.learnedTypes[key]=types end
end
function Auto.reserveTypes(name,card)
    local key=Auto.nameKey(name)
    local known=key and (Auto.learnedTypes[key] or Auto.knownTypes[key])
    if not known and name and name:find("?",1,true) then
        local raw=name:lower():gsub("[^%a?]", "")
        local found=nil
        for k,types in pairs(Auto.knownTypes) do
            if #k==#raw and #raw:gsub("%?", "")>=3 then
                local ok=true
                for i=1,#k do if raw:sub(i,i)~="?" and raw:sub(i,i)~=k:sub(i,i) then ok=false; break end end
                if ok then if found then found=nil; break end; found=types end
            end
        end
        known=found
    end
    return Auto.types(card) or known
end
function Auto.threat(foe,own)
    if not foe or not own then return nil end
    local max=0
    for _,t in ipairs(foe) do local m=Auto.multiplier(t,own); if m==nil then return nil end; max=math.max(max,m) end
    return max
end
function Auto.offense(own,foe)
    if not own or not foe then return nil end
    local max=0
    for _,t in ipairs(own) do local m=Auto.multiplier(t,foe); if m==nil then return nil end; max=math.max(max,m) end
    return max
end
-- PP zero confirmado permanece na sessao; falhas de clique ficam na batalha.
Auto.sessionEmpty={}
function Auto.resetStrategy()
    Auto.strategy={attempted={},count=0,request=nil,death=nil,nextTry=0,exhausted=table.clone(Auto.sessionEmpty), unreadable={}}
end
Auto.resetStrategy()
-- V31: somente tipos convencionais conhecidos; nunca inferir tipo do inimigo pelo nome.
Auto.moveKinds={rockslide="rock",stoneedge="rock",rockthrow="rock",rocktomb="rock",
 mudshot="ground",mudslap="ground",earthquake="ground",earthpower="ground",dig="ground",bulldoze="ground",
 waterpulse="water",watergun="water",surf="water",hydropump="water",waterfall="water",aquajet="water",
 takedown="normal",boomburst="normal",tackle="normal",scratch="normal",quickattack="normal",bodyslam="normal",
 poisonjab="poison",sludgebomb="poison",sludgewave="poison",overdrive="electric",discharge="electric",
 thunderbolt="electric",thunder="electric",thundershock="electric",spark="electric",voltswitch="electric",
 flamethrower="fire",fireblast="fire",ember="fire",firefang="fire",flareblitz="fire",heatwave="fire",
 darkpulse="dark",bite="dark",crunch="dark",nightslash="dark",foulplay="dark",
 psychic="psychic",psyshock="psychic",confusion="psychic",moonblast="fairy",dazzlinggleam="fairy",
 icebeam="ice",blizzard="ice",icepunch="ice",icefang="ice",iceshard="ice",
 airslash="flying",wingattack="flying",fly="flying",bravebird="flying",aerialace="flying",gust="flying",
 seedbomb="grass",energyball="grass",leafblade="grass",razorleaf="grass",vinewhip="grass",gigadrain="grass",
 machpunch="fighting",closecombat="fighting",drainpunch="fighting",brickbreak="fighting",rocksmash="fighting",
 focusblast="fighting",aurasphere="fighting",shadowball="ghost",shadowclaw="ghost",dragonclaw="dragon",
 dragonpulse="dragon",dracometeor="dragon",ironhead="steel",flashcannon="steel",xscissor="bug",bugbuzz="bug",uturn="bug",strugglebug="bug"}
function Auto.moveKey(raw)
    local t=tostring(raw or ""):lower():gsub("[^%a?]", "")
    if not t:find("?",1,true) then return t~="" and t or nil end
    if #t:gsub("%?", "")<4 then return nil end
    local found=nil
    for k in pairs(Auto.moveKinds) do
        if #k==#t then
            local ok=true
            for i=1,#t do local c=t:sub(i,i); if c~="?" and c~=k:sub(i,i) then ok=false; break end end
            if ok then if found then return nil end; found=k end
        end
    end
    return found
end
function Auto.effectIndicator(card)
    local e=card:FindFirstChild("Effectiveness")
    if not e or not Auto.visible(e) or not e:IsA("ImageLabel") or e.ImageTransparency>=.99 or e.Image=="" then return nil,"sem seta" end
    -- The two recorded snapshots show this exact crop for Electric vs Normal/Flying (2x).
    if e.Image=="rbxassetid://131625090461846" and e.ImageRectOffset.X==0 and e.ImageRectOffset.Y==300 then
        return 2,"UI 2x"
    end
    return nil,"UI nao mapeada"
end
function Auto.checkedEffect(kind,foeTypes,indicator)
    local calc=Auto.multiplier(kind,foeTypes)
    if calc==0 then return 0,"imunidade tipo" end
    if calc~=nil and indicator~=nil and calc~=indicator then
        -- Uma seta positiva nao distingue necessariamente 2x de 4x.
        if calc>1 and indicator>1 then return calc,"tipo+UI" end
        return nil,"conflito tipo/UI"
    end
    if calc~=nil then return calc,indicator and "tipo+UI" or "tipo" end
    if indicator~=nil then return indicator,"UI" end
    return nil,"tipo incerto"
end
-- V60: somente controles Run nativos e identificados pelo nome/rotulo exato.
function Captura.runControl(battle)
    if not Auto.visible(battle) then return nil end
    for _,name in ipairs({"Run","Flee","RunButton","FleeButton","Fugir"}) do
        local r=Auto.nativeButton(battle:FindFirstChild(name))
        if r then return r end
    end
    for _,child in ipairs(battle:GetChildren()) do
        local r=Auto.nativeButton(child)
        if r then
            local label=tostring(Auto.read(child) or ""):lower():match("^%s*(.-)%s*$")
            if label=="run" or label=="flee" or label=="fugir" then return r end
        end
    end
end
function Captura.runAtPoint(x,y)
    local main=PlayerGui:FindFirstChild("MainGui")
    local r=Captura.runControl(main and main:FindFirstChild("BattleGui"))
    if not r then return false end
    return math.abs(x-r.x)<=r.w/2 and math.abs(y-r.y)<=r.h/2
end
function Auto.scan()
    local main=PlayerGui:FindFirstChild("MainGui")
    local back=PlayerGui:FindFirstChild("BackGui")
    local battle=main and main:FindFirstChild("BattleGui")
    local party=main and main:FindFirstChild("PartyBackdrop")
    local bag=main and main:FindFirstChild("BagBackdrop")
    local own=back and back:FindFirstChild("UserHealthGui")
    local foe=back and back:FindFirstChild("FoeHealthGui")
    local v={cards={},words={},menu=false,party=Auto.visible(party),bag=Auto.visible(bag),
        active=Auto.healthVisible(own) or Auto.healthVisible(foe),own=own,foe=foe,partyRoot=party,bagRoot=bag}
    if v.active and Auto.healthVisible(own) then
        v.ownName=Auto.read(own:FindFirstChild("NameContainer"))
        v.ownHP=Auto.read(own:FindFirstChild("HealthContainer"))
        v.ownTypes=Auto.types(own)
        v.hpState,v.hp=Auto.hpFromGui(own,v.ownHP)
        v.ownTypes=v.ownTypes or Auto.reserveTypes(v.ownName,own)
        Auto.rememberTypes(v.ownName,v.ownTypes)
    end
    if Auto.healthVisible(foe) then
        v.foeName=Auto.read(foe:FindFirstChild("NameContainer"))
        v.foeTypes=Auto.types(foe)
        v.foeHP=Auto.read(foe:FindFirstChild("HealthContainer"))
    end
    v.hpNow,v.hpMax=Auto.numberPair(v.ownHP)
    v.hpRatio=v.hpNow and v.hpMax and v.hpMax>0 and v.hpNow/v.hpMax or nil
    if v.party or v.bag or not Auto.visible(battle) then return v end
    v.cancel=Auto.nativeButton(battle:FindFirstChild("Cancel"))
    v.struggle=Auto.nativeButton(battle:FindFirstChild("Struggle")) or Auto.nativeButton(battle:FindFirstChild("StruggleButton"))
    for i=1,4 do
        local card=battle:FindFirstChild("Move"..i)
        local r=Auto.nativeButton(card)
        if Auto.visible(card) then
            -- Ler PP mesmo quando o jogo desabilita o botao por falta de PP.
            local clickable=r~=nil
            r=r or Auto.rect(card)
            r.clickable=clickable
            r.raw=Auto.read(card:FindFirstChild("PPContainer"))
            r.pp,r.maxpp=Auto.numberPair(r.raw)
            r.name=Auto.read(card:FindFirstChild("MoveNameContainer"))
            local types=Auto.types(card)
            r.key=Auto.moveKey(r.name)
            r.kind=types and types[1]
            local known=r.key and Auto.moveKinds[r.key]
            local indicator,ui=Auto.effectIndicator(card)
            if r.kind and known and r.kind~=known then
                local a,b=Auto.multiplier(r.kind,v.foeTypes),Auto.multiplier(known,v.foeTypes)
                if a==0 or b==0 then r.effect=0; r.effectSource="possivel imunidade"
                else r.effect=nil; r.effectSource="conflito tipo/golpe" end
            else
                r.kind=r.kind or known
                r.effect,r.effectSource=Auto.checkedEffect(r.kind,v.foeTypes,indicator)
            end
            r.uiEffect=ui
            v.cards[i]=r
        end
    end
    v.menu=v.cancel~=nil
    if not v.menu then
        for _,r in pairs(v.cards) do if r.clickable then v.menu=true; break end end
    end
    v.monster=Auto.nativeButton(battle:FindFirstChild("Monster"))
    if not v.menu then
        v.fight=Auto.nativeButton(battle:FindFirstChild("Fight"))
        v.bagButton=Auto.nativeButton(battle:FindFirstChild("Bag"))
        v.run=Captura.runControl(battle)
    end
    v.active=v.active or v.menu or v.fight~=nil or v.struggle~=nil or v.run~=nil
    return v
end
function Auto.get(force)
    local now=os.clock()
    if force or not Auto.cache or now-Auto.lastScan>.28 then Auto.cache=Auto.scan(); Auto.lastScan=now end
    return Auto.cache
end
function Auto.click(r,permitirMochila)
    if not r or not Config.FarmAtivo or calibrandoChave or not Auto.inGame(r.o) then return false end
    if r.o:IsA("GuiButton") and (not r.o.Active or not r.o.Interactable) then return false end
    local x,y=math.floor(r.x),math.floor(r.y)
    -- Do not click through the script's own menu.
    if MainFrame.Visible then
        local p,z=MainFrame.AbsolutePosition,MainFrame.AbsoluteSize
        if x>=p.X and x<=p.X+z.X and y>=p.Y and y<=p.Y+z.Y then atualizarStatus("Mova ou minimize o painel"); return false end
    end
    return clicarCoordenadaJanela(x,y,r.o,permitirMochila)
end
function Auto.reset()
    Auto.pending=nil; Auto.failed={}
end
-- Falha de clique e temporaria, nunca equivale a PP zero.
function Auto.failedNow(i)
    local untilTime=Auto.failed[i]
    if type(untilTime)=="number" and os.clock()>=untilTime then
        Auto.failed[i]=nil; return false
    end
    return untilTime~=nil and untilTime~=false
end
function Auto.positivePP(r)
    if not r then return false end
    if r.pp~=nil then return r.pp>0 end
    local a=tostring(r.raw or ""):upper():gsub("%s",""):gsub("^PP",""):match("^([%d?]+)/[%d?]+$")
    return a~=nil and a:find("[1-9]")~=nil
end
function Auto.clearRecoveredPP(v,st,own)
    if not own or not v.menu then return end
    for _,card in pairs(v.cards) do
        if Auto.positivePP(card) then
            if st.exhausted[own] then st.exhausted[own]=nil; Auto.sessionEmpty[own]=nil end
            st.attempted["pp|"..own]=nil
            if st.unreadable then st.unreadable[own]=nil end
            return
        end
    end
end
function Auto.resolve(view,party,sinal)
    local p=Auto.pending
    if not p then return false end
    if party or not sinal then Auto.reset(); return false end
    if not view.menu then
        -- UI closed: no longer assume a click is an attack with certainty.
        p.closed=(p.closed or 0)+1
        if p.closed>=2 then Auto.reset(); return false end
        return true
    end
    p.closed=0
    local r=view.cards[p.slot]
    if r and p.pp~=nil and r.pp~=nil and r.pp<p.pp then
        Auto.stats.ppUsed=Auto.stats.ppUsed+1; Auto.reset(); return false
    end
    if os.clock()-p.time>=3.5 then
        Auto.failed[p.slot]=os.clock()+6; Auto.pending=nil
        atualizarStatus("Golpe "..p.slot.." sem resposta; tentando proximo")
        return false
    end
    return true
end
-- Seleciona por efetividade conhecida; nao estima poder ou dano real.
Auto.statusMoves={growl=true,tailwhip=true,leer=true,protect=true,detect=true,rest=true,recover=true,
    swordsdance=true,calmmind=true,nastyplot=true,agility=true,substitute=true,thunderwave=true,
    toxic=true,splash=true,helpinghand=true,roost=true,whirlwind=true,roar=true,bulkup=true,
    dragondance=true}
-- Poder base e precisao de golpes comuns (regras Pokemon convencionais).
-- Nao inventa poder exato para golpes nao catalogados, nem trata status como dano.
Auto.movePower={
 poisonjab={80,100},overdrive={80,100},boomburst={140,100},discharge={80,100},
 thunderbolt={90,100},thunder={110,70},thundershock={40,100},spark={65,100},voltswitch={70,100},
 flamethrower={90,100},fireblast={110,85},ember={40,100},firefang={65,95},flareblitz={120,100},heatwave={95,90},
 watergun={40,100},surf={90,100},hydropump={110,80},waterfall={80,100},aquajet={40,100},waterpulse={60,100},
 darkpulse={80,100},bite={60,100},crunch={80,100},nightslash={70,100},foulplay={95,100},
 psychic={90,100},psyshock={80,100},confusion={50,100},moonblast={95,100},dazzlinggleam={80,100},
 earthquake={100,100},earthpower={90,100},mudshot={55,95},mudslap={20,100},dig={80,100},bulldoze={60,100},
 icebeam={90,100},blizzard={110,70},icepunch={75,100},icefang={65,95},iceshard={40,100},
 airslash={75,95},wingattack={60,100},fly={90,95},bravebird={120,100},aerialace={60,100},gust={40,100},
 seedbomb={80,100},energyball={90,100},leafblade={90,100},razorleaf={55,95},vinewhip={45,100},gigadrain={75,100},
 machpunch={40,100},closecombat={120,100},drainpunch={75,100},brickbreak={75,100},rocksmash={40,100},
 focusblast={120,70},aurasphere={80,100},tackle={40,100},scratch={40,100},quickattack={40,100},
 bodyslam={85,100},hyperbeam={150,90},sludgebomb={90,100},sludgewave={95,100},
 shadowball={80,100},shadowclaw={70,100},dragonclaw={80,100},dragonpulse={85,100},dracometeor={130,90},
 rockslide={75,90},stoneedge={100,80},rockthrow={50,90},rocktomb={60,95},takedown={90,85},ironhead={80,100},flashcannon={80,100},
 xscissor={80,100},bugbuzz={90,100},uturn={70,100},strugglebug={50,100},
}
-- V44: estimativa, nao simulacao exata de dano. Sem stats/abilities do adversario.
for key,def in pairs({aquatail={90,90,"water"},dynamicpunch={100,50,"fighting"},
    bulletpunch={40,100,"steel"},shadowsneak={40,100,"ghost"},
    powergem={80,100,"rock"},scald={80,100,"water"},
    liquidation={85,100,"water"},crabhammer={100,90,"water"},
    seedflare={120,85,"grass"},energyball={90,100,"grass"},
    dazzlinggleam={80,100,"fairy"},drainingkiss={50,100,"fairy"},
    leafstorm={130,90,"grass"},woodhammer={120,100,"grass"},
    rocktomb={60,95,"rock"}}) do
    if def[1]>0 then Auto.movePower[key]={def[1],def[2]}; Auto.moveKinds[key]=def[3] end
end
Auto.movePower.flamecharge={50,100}; Auto.moveKinds.flamecharge="fire"
Auto.movePower.acrobatics={55,100}; Auto.moveKinds.acrobatics="flying"
Auto.statusMoves.shellsmash=true; Auto.statusMoves.raindance=true; Auto.statusMoves.sunnyday=true
Auto.statusMoves.endeavor=true; Auto.statusMoves.bellydrum=true; Auto.statusMoves.recover=true
Auto.statusMoves.softboiled=true; Auto.statusMoves.slackoff=true; Auto.statusMoves.milkdrink=true
Auto.memoryMoves={}
Auto.observedParty={}
Auto.priorityMoves={quickattack=true,aquajet=true,machpunch=true,iceshard=true,bulletpunch=true,shadowsneak=true}
Auto.penaltyMoves={hyperbeam=.52,fly=.56,dig=.56,takedown=.8,bravebird=.82,flareblitz=.82,dracometeor=.82,closecombat=.87,leafstorm=.80,woodhammer=.82,voltswitch=.75,uturn=.75}
Auto.recoveryMoves={drainpunch=true,gigadrain=true,drainingkiss=true}
Auto.selfHealMoves={recover=true,roost=true,slackoff=true,softboiled=true,milkdrink=true}
function Auto.canSelfHeal(view,r,key)
    if not Config.SmartBattle or not Config.SmartRecovery or not Auto.selfHealMoves[key] or not Auto.positivePP(r) then return false end
    if not view.hpRatio or view.hpRatio>.40 or view.hpRatio<=0 or not view.foeTypes or not view.ownTypes then return false end
    local risk=Auto.threat(view.foeTypes,view.ownTypes)
    local own=Auto.nameKey(view.ownName)
    return own~=nil and risk~=nil and risk<=.5 and not (Auto.strategy.selfHealUsed and Auto.strategy.selfHealUsed[own])
end
function Auto.scoreMove(r,view)
    local key=r.key or Auto.moveKey(r.name)
    local data=key and Auto.movePower[key]
    local effect=r.effect
    local confidence=effect~=nil and 1 or (r.uiEffect=="sem seta" and .60 or .15)
    local score=(data and data[1]*data[2]/100 or 55)*(effect or 1)*confidence
    if view.ownTypes and r.kind and table.find(view.ownTypes,r.kind) then score=score*1.5 end
    score=score*(Auto.penaltyMoves[key] or 1)
    if Auto.recoveryMoves[key] and view.hpRatio and view.hpRatio<.55 then score=score*1.2 end
    if Auto.priorityMoves[key] and view.hpRatio and view.hpRatio<.30 then score=score*1.12 end
    if r.pp==nil and not Auto.positivePP(r) then score=score*.85 end
    return score
end
function Auto.rememberMoves(v)
    local key=Auto.nameKey(v.ownName)
    if not key or not v.menu then return end
    local list={}
    for _,r in pairs(v.cards) do
        if r.kind and r.key and not Auto.statusMoves[r.key] and r.pp~=0 then
            list[#list+1]={kind=r.kind,key=r.key,name=r.name,pp=r.pp,raw=r.raw}
        end
    end
    if #list>0 then Auto.memoryMoves[key]=list
    elseif v.cards[1] and v.cards[2] and v.cards[3] and v.cards[4] and v.cards[1].pp==0 and v.cards[2].pp==0 and v.cards[3].pp==0 and v.cards[4].pp==0 then Auto.memoryMoves[key]={} end
end
function Auto.reserveOff(c,foe)
    local list=c.key and Auto.memoryMoves[c.key]
    if not list or not foe then return c.off end
    if #list==0 then return 0 end
    local best=nil
    for _,r in ipairs(list) do
        local m=Auto.multiplier(r.kind,foe)
        if m~=nil then best=math.max(best or 0,m) end
    end
    return best or c.off
end
function Auto.rankMoves(view,strategic)
    local list={}
    for i=1,4 do
        local r=view.cards[i]
        if r and r.clickable~=false and r.pp~=0 and not Auto.failedNow(i) then
            local key=r.key or Auto.moveKey(r.name)
            local status=key and Auto.statusMoves[key] or false
            local effect=r.effect
            local conflict=r.effectSource and r.effectSource:find("conflito",1,true)
            -- Desconhecido nao significa zero PP, nem imunidade, nem 1x confirmado.
            -- Sem seta: candidato provavelmente neutro, abaixo de 1x confirmado.
            -- Outros desconhecidos: ultima alternativa, nunca acima de dano confirmado.
            local recover=strategic and status and Auto.canSelfHeal(view,r,key)
            if recover or (effect~=0 and (not strategic or (not status and not conflict))) then
                local priority=effect or (not conflict and r.uiEffect=="sem seta" and .9 or .1)
                local data=key and Auto.movePower[key]
                local score=(data and data[1]*data[2]/100 or 65)*priority
                if view.ownTypes and r.kind and table.find(view.ownTypes,r.kind) then score=score*1.5 end
                if strategic and Config.SmartBattle then score=Auto.scoreMove(r,view) end
                -- V49: efetividade e um criterio primario, nao um multiplicador que
                -- pode ser ultrapassado por poder/STAB. Vale tambem no fallback.
                -- Cura propria elegivel e uma acao distinta, avaliada no grupo neutro.
                if recover then priority=1; score=110
                elseif status then priority=-1 end
                list[#list+1]={slot=i,r=r,score=strategic and score or 0,effect=priority}
            end
        end
    end
    table.sort(list,function(a,b)
        if a.effect~=b.effect then return a.effect>b.effect end
        if a.score~=b.score then return a.score>b.score end
        return a.slot<b.slot
    end)
    return list
end
-- V30: distinguish known PP exhaustion from unconfirmed clicks.
-- Require the full four-card menu and a stable observation before opening team.
function Auto.ppExhaustion(view)
    if not view.menu then return nil end
    local zero,failed,blocked,unknown,present=0,0,0,0,0
    for i=1,4 do
        local r=view.cards[i]
        if not r then unknown=unknown+1
        else
            present=present+1
            if r.pp==0 then zero=zero+1
            elseif Auto.positivePP(r) and r.clickable~=false and r.effect~=0 then
                -- PP positivo tem prioridade, mesmo durante cooldown de clique.
                return nil
            elseif r.effect==0 or r.clickable==false then blocked=blocked+1
            elseif Auto.failedNow(i) then failed=failed+1
            else unknown=unknown+1 end
        end
    end
    if zero==4 then return "zero" end
    if present==0 then return nil end
    if unknown>0 then return "unreadable" end
    if zero+failed==4 then return "failed" end
    if zero+failed+blocked==4 then return "blocked" end
    return nil
end
-- V45: fallback only for the active Pokemon after no eligible reserve.
function Auto.noReserve(v)
    local key=Auto.nameKey(v.ownName) or v.ownName
    return key and Auto.strategy.noReserve==key
end
function Auto.lastMove(view)
    if view.struggle then return view.struggle,nil end
    for i=1,4 do
        local r=view.cards[i]
        if r and r.clickable~=false and (r.key=="struggle" or Auto.nameKey(r.name)=="struggle") and not Auto.failedNow(i) then return r,i end
    end
    if Auto.noReserve(view) then
        local fallback=Auto.rankMoves(view,false)
        if fallback[1] then return fallback[1].r,fallback[1].slot end
    end
end
function Auto.attack(view)
    local ranked=Auto.rankMoves(view,Config.AtaqueEstrategico)
    for _,item in ipairs(ranked) do
        local i,r=item.slot,item.r
        if Auto.partyClick(r) then
            if Auto.selfHealMoves[r.key or ""] then
                local own=Auto.nameKey(view.ownName)
                if own then Auto.strategy.selfHealUsed=Auto.strategy.selfHealUsed or {}; Auto.strategy.selfHealUsed[own]=true end
            end
            Auto.pending={slot=i,pp=r.pp,time=os.clock(),closed=0}
            atualizarStatus("Golpe "..i.." | "..(r.name or "?").." | "..(r.effect and tostring(r.effect).."x" or "tipo ?").." | "..(r.raw or "PP ?"))
            return true
        end
    end
    local r,i=Auto.lastMove(view)
    if r and Auto.partyClick(r) then
        if i then Auto.pending={slot=i,pp=r.pp,time=os.clock(),closed=0} end
        atualizarStatus("Ultima alternativa | "..(r.name or "Struggle"))
        return true
    end
    -- A few games trigger Struggle from Fight rather than a visible move card.
    -- Reopen only twice per Pokemon per battle, never blindly click a zero-PP slot.
    if Auto.noReserve(view) and Auto.ppExhaustion(view)=="zero" and view.cancel then
        local st=Auto.strategy
        if (st.lastFightTries or 0)<2 and os.clock()>=(st.lastFightNext or 0) and Auto.click(view.cancel) then
            st.lastFightTries=(st.lastFightTries or 0)+1; st.lastFightNext=os.clock()+3
            atualizarStatus("Sem PP | reabrindo Fight para Struggle")
            return true
        end
    end
    local waiting=false
    for i,r in pairs(view.cards) do
        if Auto.positivePP(r) and Auto.failedNow(i) then waiting=true end
    end
    atualizarStatus(waiting and "PP positivo | repetindo golpe apos pausa" or (Auto.noReserve(view) and "Sem reservas | aguardando golpe de emergencia do jogo" or "Sem ataque selecionavel | veja leitura na aba Farm"))
    return false
end

-- V58: a selecao representa a colecao possuida, nao os alvos.
function Captura.base(nome)
    if type(nome)~="string" or nome=="" or nome:find("?",1,true) then return nil end
    nome=nome:match("^%s*(.-)%s*$")
    local low=nome:lower()
    if low:sub(1,6)=="shiny " then nome=nome:sub(7) end
    if nome:lower():sub(-8)==" (shiny)" then nome=nome:sub(1,-9) end
    return nome~="" and nome or nil
end
function Captura.alvo(view)
    if not capturaLiberada() then return nil end
    local nome=Captura.base((view or Auto.get(true)).foeName)
    if not nome then return nil end
    local key=Captura.normalizar(nome)
    if key=="" or Captura.selecionados[key] then return nil end
    return nome
end
function Captura.marcar(nome)
    nome=Captura.base(nome)
    if not nome then return false end
    local key=Captura.normalizar(nome)
    if key=="" or #nome>70 then return false end
    local found=false
    for _,n in ipairs(Captura.nomes) do
        if Captura.normalizar(n)==key then nome=n; found=true; break end
    end
    if not found then
        table.insert(Captura.nomes,nome)
        table.sort(Captura.nomes,function(a,b) return a:lower()<b:lower() end)
    end
    Captura.selecionados[key]=nome
    Captura.atualizarLista()
    if Save.pronto then Save.gravar() else Save.solicitar() end
    return true
end
function Captura.ativa()
    return ScreenGui.Parent ~= nil and Config.FarmAtivo and not calibrandoChave and capturaLiberada()
end
function Captura.tentar(alvo,menuGolpesAberto)
    if not Captura.ativa() or Captura.pendente then return false end
    Captura.pendente={nome=alvo,key=Captura.normalizar(alvo),phase="open",next=0,deadline=os.clock()+18,attempts=0}
    Captura.ultimo=os.clock()
    atualizarStatus("Captura | novo: "..alvo)
    return true
end

-- =====================================================================
-- CONTROLES MODERNOS DO MENU (SWITCHES + CONTADOR DE POKÉBOLAS + CALIBRADOR)
-- =====================================================================
local function criarToggle(texto, chaveConfig, ordem, destaque, pagina)
    local Row = Instance.new("TextButton")
    Row.LayoutOrder = ordem
    Row.Size = UDim2.new(1, 0, 0, 42)
    Row.BackgroundColor3 = Tema.BgCard
    Row.BorderSizePixel = 0
    Row.Text = ""
    Row.AutoButtonColor = false
    Row.Parent = pagina or Content

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Row

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Tema.BordaSutil
    Stroke.Thickness = 1
    Stroke.Parent = Row

    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(1, -56, 1, 0)
    Lbl.Position = UDim2.new(0, 10, 0, 0)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = texto
    Lbl.TextColor3 = Tema.TextoClaro
    Lbl.Font = destaque and Enum.Font.GothamBold or Enum.Font.GothamSemibold
    Lbl.TextSize = 12
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.Parent = Row

    local SwitchTrack = Instance.new("Frame")
    SwitchTrack.Size = UDim2.new(0, 34, 0, 16)
    SwitchTrack.Position = UDim2.new(1, -44, 0.5, -8)
    SwitchTrack.BackgroundColor3 = Tema.BordaSutil
    SwitchTrack.BorderSizePixel = 0
    SwitchTrack.Parent = Row

    local TrackCorner = Instance.new("UICorner")
    TrackCorner.CornerRadius = UDim.new(1, 0)
    TrackCorner.Parent = SwitchTrack

    local SwitchKnob = Instance.new("Frame")
    SwitchKnob.Size = UDim2.new(0, 12, 0, 12)
    SwitchKnob.Position = UDim2.new(0, 2, 0.5, -6)
    SwitchKnob.BackgroundColor3 = Color3.fromRGB(220, 226, 238)
    SwitchKnob.BorderSizePixel = 0
    SwitchKnob.Parent = SwitchTrack

    local KnobCorner = Instance.new("UICorner")
    KnobCorner.CornerRadius = UDim.new(1, 0)
    KnobCorner.Parent = SwitchKnob

    local function renderizar(animado)
        local ativo = Config[chaveConfig]
        local corAtiva = destaque and Tema.VerdeAtivo or Tema.AcentoPrim
        local targetTrack = ativo and corAtiva or Tema.BordaSutil
        local targetKnob = ativo and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
        local targetStroke = ativo and corAtiva or Tema.BordaSutil
        local targetBg = (ativo and destaque) and Color3.fromRGB(18, 36, 28) or Tema.BgCard

        if animado then
            tween(SwitchTrack, 0.2, { BackgroundColor3 = targetTrack })
            tween(SwitchKnob, 0.22, { Position = targetKnob }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            tween(Stroke, 0.2, { Color = targetStroke })
            tween(Row, 0.2, { BackgroundColor3 = targetBg })
        else
            SwitchTrack.BackgroundColor3 = targetTrack
            SwitchKnob.Position = targetKnob
            Stroke.Color = targetStroke
            Row.BackgroundColor3 = targetBg
        end
    end

    Row.MouseEnter:Connect(function()
        if not (Config[chaveConfig] and destaque) then
            tween(Row, 0.15, { BackgroundColor3 = Tema.BgCardHover })
        end
    end)

    Row.MouseLeave:Connect(function()
        local targetBg = (Config[chaveConfig] and destaque) and Color3.fromRGB(18, 36, 28) or Tema.BgCard
        tween(Row, 0.15, { BackgroundColor3 = targetBg })
    end)

    Row.MouseButton1Click:Connect(function()
        Config[chaveConfig] = not Config[chaveConfig]
        Save.solicitar()
        if chaveConfig == "FarmAtivo" then
            if PP.pendente then
                local p=PP.pendente
                if p.slot then PP.registrar(p.slot,p.chave,nil,nil,nil) end
                PP.pendente=nil; PP.status="PP pendente: confira apos pausa"; PP.atualizar(false); Save.solicitar()
            end
            golpesSemPP = {}
            ultimoFight = -math.huge
            ultimoAtaque = -math.huge
            emBatalhaConfirmada = false
            ultimoSinalBatalha = 0
            if not Config.FarmAtivo and Auto.releaseGuard then Auto.releaseGuard() end
            atualizarStatus(Config.FarmAtivo and "Farm ativo!" or "Pausado")
        end
        renderizar(true)
    end)

    renderizar(false)
    table.insert(Save.visual.refresh,renderizar)
    return Row
end

do
    local page=Pages.IA
    legenda(page,0,"ESTRATEGIA LOCAL | dano esperado, STAB, precisao, riscos e memoria de golpes. Nao e IA generativa.",54)
    criarToggle("Estrategia avancada", "SmartBattle", 1, true,page)
    criarToggle("Priorizar XP de um Pokemon", "XPFocus", 2,false,page)
    local function field(order,value,placeholder,apply)
        local b=Instance.new("TextBox")
        b.LayoutOrder=order; b.Size=UDim2.new(1,0,0,34); b.Text=tostring(value); b.PlaceholderText=placeholder; b.ClearTextOnFocus=false
        b.BackgroundColor3=Tema.BgCard; b.TextColor3=Tema.TextoClaro; b.Font=Enum.Font.Gotham; b.TextSize=12; b.BorderSizePixel=0; b.Parent=page
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,7)
        b.FocusLost:Connect(function() b.Text=tostring(apply(b.Text)); Save.solicitar() end)
    end
    legenda(page,3,"Nome exato do Pokemon a treinar (ex.: Swampert)",28)
    field(4,Config.XPTarget,"Nome do Pokemon",function(t) Config.XPTarget=t:sub(1,70); return Config.XPTarget end)
    legenda(page,5,"XP: procura o alvo vivo com HP >=45% e risco de tipo <=1x. Nao garante XP exclusivo; depende das regras do jogo.",57)
    criarToggle("Potion automatica (experimental)", "SmartPotion",6,false,page)
    criarToggle("Revive automatico (experimental)", "SmartRevive",7,false,page)
    legenda(page,8,"Usar Potion quando HP estiver abaixo de (%):",28)
    field(9,Config.PotionThreshold,"10 a 70",function(t) Config.PotionThreshold=math.clamp(tonumber(t) or 30,10,70); return Config.PotionThreshold end)
    Auto.smartLabel=legenda(page,10,"Itens: desligados | aguardando batalha",65)
    local b=Instance.new("TextButton"); b.LayoutOrder=11; b.Size=UDim2.new(1,0,0,35); b.Text="Liberar apos fechar mochila manualmente"; b.BackgroundColor3=Tema.BgCard; b.TextColor3=Tema.TextoClaro; b.Font=Enum.Font.Gotham; b.TextSize=11; b.Parent=page
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,7)
    b.Activated:Connect(function() if not Auto.get(true).bag and not Auto.get(true).party then Auto.itemHold=nil; Auto.item=nil; Auto.smartLabel.Text="Liberado | itens bloqueados nesta batalha"; Auto.strategy.itemAttempt=true end end)
    local export=Instance.new("TextButton"); export.LayoutOrder=12; export.Size=UDim2.new(1,0,0,35); export.Text="Exportar interface da mochila (JSON)"; export.BackgroundColor3=Tema.BgCard; export.TextColor3=Tema.TextoClaro; export.Font=Enum.Font.Gotham; export.TextSize=11; export.Parent=page
    Instance.new("UICorner",export).CornerRadius=UDim.new(0,7)
    export.Activated:Connect(function() if Auto.exportItems then Auto.exportItems() end end)
    legenda(page,13,"Itens experimentais: uma tentativa por batalha. Se falhar, fecha menus reconhecidos; nao adivinha o alvo.",70)
    criarToggle("Recuperar HP com golpes seguros", "SmartRecovery",14,false,page)
    criarToggle("Monitor anti-travamento", "Watchdog",15,true,page)
    Auto.guardLabel=legenda(page,16,"Monitor: aguardando",65)
    Auto.statsLabel=legenda(page,17,"Estatisticas da sessao",150)
    local resume=Instance.new("TextButton"); resume.LayoutOrder=18; resume.Size=UDim2.new(1,0,0,35); resume.Text="Liberar monitor apos corrigir"; resume.BackgroundColor3=Tema.BgCard; resume.TextColor3=Tema.TextoClaro; resume.Font=Enum.Font.Gotham; resume.TextSize=12; resume.Parent=page
    Instance.new("UICorner",resume).CornerRadius=UDim.new(0,7)
    resume.Activated:Connect(function() if Auto.releaseGuard then Auto.releaseGuard() end end)
    local diag=Instance.new("TextButton"); diag.LayoutOrder=19; diag.Size=UDim2.new(1,0,0,35); diag.Text="Exportar diagnostico do monitor"; diag.BackgroundColor3=Tema.BgCard; diag.TextColor3=Tema.TextoClaro; diag.Font=Enum.Font.Gotham; diag.TextSize=12; diag.Parent=page
    Instance.new("UICorner",diag).CornerRadius=UDim.new(0,7)
    diag.Activated:Connect(function() if Auto.exportGuard then Auto.exportGuard() end end)
    legenda(page,20,"APRENDER GOLPES | protecao contra substituicao indevida",38)
    criarToggle("Analisar aprendizado automaticamente", "AutoLearnMoves",21,true,page)
    criarToggle("Priorizar PP e farm", "LearnFarm",22,false,page)
    criarToggle("Permitir substituir golpe conhecido", "LearnReplace",23,false,page)
    Auto.learnLabel=legenda(page,24,"Aprendizado: aguardando oferta",85)
    legenda(page,25,"Sem melhoria segura: recusa automatica",32)
    legenda(page,26,"Recusa automatica preserva os 4 golpes quando a leitura falhar. Substituicao exige leitura segura. TAB minimiza painel.",65)
end
criarToggle("Farm Geral", "FarmAtivo", 1, true)
criarToggle("Patrulhar area de encontros", "AndarMato", 2, false)
criarToggle("Explorar sem mato (automatico)", "FarmSemMato", 10, false)
criarToggle("Forcar modo caverna", "ForcarCaverna", 11, false)
criarToggle("Auto Batalha", "AutoBatalha", 3, false)
criarToggle("Auto Troca (0 HP)", "AutoTroca", 4, false)
criarToggle("Pontuacao estrategica de golpes", "AtaqueEstrategico", 5, false)
criarToggle("Troca estrategica (gasta turno)", "TrocaEstrategica", 6, false)
criarToggle("Trocar quando acabar PP", "TrocaSemPP", 7, false)
criarToggle("Modo NPC | clicar e batalhar", "FarmNPC", 12, true)
Auto.npcLabel=legenda(Content,13,"NPC: desligue Farm Geral, aponte para o treinador e pressione F8. Depois ligue o modo NPC e Farm Geral.",65)
legenda(Content,14,"Modo NPC substitui patrulha e captura. Fique perto do treinador e ligue Auto Batalha + Farm Geral. Selecione somente NPC de batalha repetivel.",64)
-- V38: monitor somente leitura; nenhuma configuracao manual de PP.
PP.monitor = legenda(Pages.Equipe,100,"PP automatico | aguardando menu de golpes",150)
legenda(Pages.Equipe,101,"PP ilegivel nao significa zero. Se nenhum ataque com PP positivo for identificado, busca outra reserva. Nenhuma entrada manual.",60)

-- Aba Captura: colecao paginada, sem contador manual ou calibracao.
criarToggle("Capturar especies que faltam", "AutoCaptura", 1, true, Pages.Captura)
criarToggle("Modo Run | somente capturar", "CapturaRun", 2, true, Pages.Captura)
criarToggle("Recusar apelido apos captura", "RecusarApelido", 3, false, Pages.Captura)
legenda(Pages.Captura,0,"POKEDEX | Marque os que voce JA TEM. Os demais sao alvos.",42)
Captura.info=legenda(Pages.Captura,4,"Mochila: leitura automatica | aguardando captura",42)
Captura.atualizarBolas=function(texto) Captura.info.Text=texto end
legenda(Pages.Captura,5,"Run so funciona junto da captura: foge dos repetidos, nao ataca e captura os que faltam. Shiny conta como a mesma especie.",60)
do
    local page = Pages.Captura
    local function arredondar(obj)
        local c=Instance.new("UICorner",obj); c.CornerRadius=UDim.new(0,7)
    end
    local function botao(parent,txt,ordem)
        local b=Instance.new("TextButton")
        b.Text=txt; b.LayoutOrder=ordem; b.Size=UDim2.new(1,0,0,30)
        b.BackgroundColor3=Tema.BgCard; b.TextColor3=Tema.TextoClaro
        b.Font=Enum.Font.GothamSemibold; b.TextSize=12; b.BorderSizePixel=0
        b.Parent=parent; arredondar(b); return b
    end
    local function campo(txt,ordem)
        local b=Instance.new("TextBox")
        b.LayoutOrder=ordem; b.Size=UDim2.new(1,0,0,34); b.Text=""
        b.PlaceholderText=txt; b.ClearTextOnFocus=false
        b.BackgroundColor3=Tema.BgCard; b.TextColor3=Tema.TextoClaro
        b.PlaceholderColor3=Tema.TextoSec; b.Font=Enum.Font.Gotham; b.TextSize=12
        b.BorderSizePixel=0; b.Parent=page; arredondar(b); return b
    end
    local titulo=legenda(page,30,"POKEDEX  /  MINHA COLECAO",25)
    local busca=campo("Pesquisar: Pikachu, Eevee...",31)
    local resumo=legenda(page,32,"",25)
    local filtro=botao(page,"Filtro: todos",33)
    local limpar=botao(page,"Limpar minha colecao (2 cliques)",34)
    local extra=campo("Nome personalizado ou forma especial",35)
    local adicionar=botao(page,"Marcar nome como possuido",36)
    local lote=campo("Cole nomes separados por virgula ou ;",6)
    local aplicar=botao(page,"Marcar todos os nomes digitados",7)
    aplicar.Activated:Connect(function()
        for nome in lote.Text:gmatch("[^,;\n]+") do Captura.marcar(nome) end
        lote.Text=""
    end)
    local navega=Instance.new("Frame"); navega.LayoutOrder=37; navega.Size=UDim2.new(1,0,0,32)
    navega.BackgroundTransparency=1; navega.Parent=page
    local anterior=botao(navega,"<",1); anterior.Size=UDim2.new(0,44,1,0)
    local proximo=botao(navega,">",3); proximo.Size=UDim2.new(0,44,1,0); proximo.Position=UDim2.new(1,-44,0,0)
    local numero=legenda(navega,2,"",32); numero.Size=UDim2.new(1,-96,1,0); numero.Position=UDim2.new(0,48,0,0); numero.TextXAlignment=Enum.TextXAlignment.Center
    local lista=Instance.new("Frame"); lista.LayoutOrder=38; lista.BackgroundTransparency=1
    lista.Size=UDim2.new(1,0,0,0); lista.AutomaticSize=Enum.AutomaticSize.Y; lista.Parent=page
    local layout=Instance.new("UIListLayout",lista); layout.Padding=UDim.new(0,4); layout.SortOrder=Enum.SortOrder.LayoutOrder
    local atual, somente, porPagina=1,0,18
    local filtros={[0]="Todos",[1]="Possuidos",[2]="Faltam"}
    filtro.Text="Filtro: "..filtros[somente]
    local function atualizar()
        for _,v in ipairs(lista:GetChildren()) do if v:IsA("GuiButton") then v:Destroy() end end
        local achados={}; local q=Captura.normalizar(busca.Text)
        for _,nome in ipairs(Captura.nomes) do
            local chave=Captura.normalizar(nome)
            if (q=="" or chave:find(q,1,true)) and (somente==0 or (somente==1 and Captura.selecionados[chave]) or (somente==2 and not Captura.selecionados[chave])) then
                table.insert(achados,nome)
            end
        end
        local total=math.max(1,math.ceil(#achados/porPagina)); atual=math.clamp(atual,1,total)
        numero.Text=atual.." / "..total.."  |  "..#achados.." nomes"
        resumo.Text=Captura.quantidade().." possuidos  |  "..math.max(0,#Captura.nomes-Captura.quantidade()).." faltam"
        for i=(atual-1)*porPagina+1,math.min(#achados,atual*porPagina) do
            local nome=achados[i]; local chave=Captura.normalizar(nome)
            local marcado=Captura.selecionados[chave]~=nil
            local b=botao(lista,(marcado and "[TENHO]  " or "[FALTA]  ")..nome,i)
            b.TextXAlignment=Enum.TextXAlignment.Left
            local pad=Instance.new("UIPadding",b); pad.PaddingLeft=UDim.new(0,10)
            if marcado then b.BackgroundColor3=Color3.fromRGB(20,72,51) end
            b.Activated:Connect(function()
                if Captura.selecionados[chave] then Captura.selecionados[chave]=nil else Captura.selecionados[chave]=nome end
                Save.gravar()
                atualizar()
            end)
        end
    end
    busca:GetPropertyChangedSignal("Text"):Connect(function() atual=1; atualizar() end)
    anterior.Activated:Connect(function() atual-=1; atualizar() end)
    proximo.Activated:Connect(function() atual+=1; atualizar() end)
    filtro.Activated:Connect(function() somente=(somente+1)%3; atual=1; filtro.Text="Filtro: "..filtros[somente]; atualizar() end)
    local confirmarAte=0
    limpar.Activated:Connect(function()
        if os.clock()>confirmarAte or confirmarAte==0 then confirmarAte=os.clock()+5; limpar.Text="Confirme: limpar em ate 5s"; task.delay(5,function() if limpar.Parent and os.clock()>=confirmarAte then limpar.Text="Limpar minha colecao (2 cliques)" end end); return end
        confirmarAte=0; limpar.Text="Limpar minha colecao (2 cliques)"; table.clear(Captura.selecionados); Save.gravar(); atualizar()
    end)
    adicionar.Activated:Connect(function()
        local nome=extra.Text:match("^%s*(.-)%s*$"); local chave=Captura.normalizar(nome)
        if chave=="" or #nome>70 then return end
        local existente=false
        for _,n in ipairs(Captura.nomes) do if Captura.normalizar(n)==chave then nome=n; existente=true; break end end
        if not existente then table.insert(Captura.nomes,nome); table.sort(Captura.nomes,function(a,b) return a:lower()<b:lower() end) end
        Captura.marcar(nome); extra.Text=""; busca.Text=nome; atual=1; atualizar()
    end)
    Captura.atualizarLista=atualizar
    atualizar()
end
-- Cabeçalho da seção de calibração
local Sep = Instance.new("TextLabel")
Sep.LayoutOrder = 1
Sep.Size = UDim2.new(1, 0, 0, 18)
Sep.BackgroundTransparency = 1
Sep.Text = "RECONHECIMENTO AUTOMATICO"
Sep.TextColor3 = Tema.TextoSec
Sep.Font = Enum.Font.GothamBold
Sep.TextSize = 10
Sep.TextXAlignment = Enum.TextXAlignment.Left
Sep.Parent = Pages.Calibracao

local AtualizarLinhasUI = {}

for idx, chave in ipairs(OrdemCalibracao) do
    local pt = Pontos[chave]
    local Row = Instance.new("Frame")
    Row.LayoutOrder = 8 + idx
    Row.Size = UDim2.new(1, 0, 0, 32)
    Row.BackgroundColor3 = Tema.BgCard
    Row.BorderSizePixel = 0
    local ehCaptura = chave == "Bag" or chave == "Pokebola" or chave == "Use" or chave == "NoApelido"
    Row.Parent = Pages.Captura

    local RowCorner = Instance.new("UICorner")
    RowCorner.CornerRadius = UDim.new(0, 6)
    RowCorner.Parent = Row

    local RowStroke = Instance.new("UIStroke")
    RowStroke.Color = Tema.BordaSutil
    RowStroke.Thickness = 1
    RowStroke.Parent = Row

    local CorBox = Instance.new("Frame")
    CorBox.Name = "CalibrationSwatch"
    CorBox.Size = UDim2.new(0, 11, 0, 11)
    CorBox.Position = UDim2.new(0, 8, 0.5, -5)
    CorBox.BackgroundColor3 = Color3.fromRGB(65, 72, 88)
    CorBox.BorderSizePixel = 0
    CorBox.Parent = Row

    local CorCorner = Instance.new("UICorner")
    CorCorner.CornerRadius = UDim.new(1, 0)
    CorCorner.Parent = CorBox

    local NomeLbl = Instance.new("TextLabel")
    NomeLbl.Size = UDim2.new(1, -158, 1, 0)
    NomeLbl.Position = UDim2.new(0, 25, 0, 0)
    NomeLbl.BackgroundTransparency = 1
    NomeLbl.Text = pt.nome
    NomeLbl.TextColor3 = Tema.TextoClaro
    NomeLbl.Font = Enum.Font.Gotham
    NomeLbl.TextSize = 11
    NomeLbl.TextXAlignment = Enum.TextXAlignment.Left
    NomeLbl.Parent = Row

    local CalBtn = Instance.new("TextButton")
    CalBtn.Size = UDim2.new(0, 92, 0, 24)
    CalBtn.Position = UDim2.new(1, -126, 0.5, -12)
    CalBtn.BackgroundColor3 = Tema.BgCardHover
    CalBtn.Text = "Calibrar"
    CalBtn.TextColor3 = Tema.TextoClaro
    CalBtn.Font = Enum.Font.GothamSemibold
    CalBtn.TextSize = 10
    CalBtn.AutoButtonColor = false
    CalBtn.BorderSizePixel = 0
    CalBtn.Parent = Row

    local CalCorner = Instance.new("UICorner")
    CalCorner.CornerRadius = UDim.new(0, 4)
    CalCorner.Parent = CalBtn

    local TestBtn = Instance.new("TextButton")
    TestBtn.Size = UDim2.new(0, 30, 0, 24)
    TestBtn.Position = UDim2.new(1, -32, 0.5, -12)
    TestBtn.BackgroundColor3 = Tema.BordaSutil
    TestBtn.Text = "T"
    TestBtn.TextColor3 = Tema.TextoSec
    TestBtn.Font = Enum.Font.GothamBold
    TestBtn.TextSize = 10
    TestBtn.AutoButtonColor = false
    TestBtn.BorderSizePixel = 0
    TestBtn.Parent = Row

    local TestCorner = Instance.new("UICorner")
    TestCorner.CornerRadius = UDim.new(0, 4)
    TestCorner.Parent = TestBtn

    TestBtn.MouseEnter:Connect(function()
        tween(TestBtn, 0.12, { BackgroundColor3 = Tema.AcentoPrim, TextColor3 = Tema.TextoClaro })
    end)
    TestBtn.MouseLeave:Connect(function()
        tween(TestBtn, 0.12, { BackgroundColor3 = Tema.BordaSutil, TextColor3 = Tema.TextoSec })
    end)

    local function atualizarLinha()
        if calibrandoChave == chave then
            tween(CalBtn, 0.15, { BackgroundColor3 = Color3.fromRGB(220, 145, 25) })
            CalBtn.Text = "Clique la..."
            RowStroke.Color = Color3.fromRGB(220, 145, 25)
        elseif pt.rx and pt.ry then
            tween(CalBtn, 0.2, { BackgroundColor3 = Tema.VerdeAtivo })
            CalBtn.Text = "OK"
            RowStroke.Color = Color3.fromRGB(34, 95, 65)
            if pt.cor then
                CorBox.BackgroundColor3 = pt.cor
            end
        else
            tween(CalBtn, 0.15, { BackgroundColor3 = Tema.BgCardHover })
            CalBtn.Text = "Calibrar"
            RowStroke.Color = Tema.BordaSutil
        end
    end

    AtualizarLinhasUI[chave] = atualizarLinha
    atualizarLinha()

    CalBtn.MouseButton1Click:Connect(function()
        if calibrandoChave == chave then
            calibrandoChave = nil
            MiraFrame.Visible = false
            atualizarStatus("Calibracao cancelada")
            atualizarLinha()
            return
        end

        local anterior = calibrandoChave
        calibrandoChave = chave
        if anterior and AtualizarLinhasUI[anterior] then
            AtualizarLinhasUI[anterior]()
        end

        MiraFrame.Visible = true
        atualizarLinha()
        atualizarStatus("Clique em cima de: " .. pt.nome)
    end)

    TestBtn.MouseButton1Click:Connect(function()
        if not pt.rx then
            atualizarStatus("Calibre " .. pt.nome .. " primeiro")
            return
        end
        if chave == "MenuGolpes" then
            atualizarStatus(pontoVisivelNaTela(chave) and "Menu de golpes detectado" or "Menu de golpes nao detectado")
            return
        end
        atualizarStatus("Testando clique: " .. pt.nome)
        clicarPontoCalibrado(chave)
    end)
end

-- =====================================================================
-- CAPTURA DO CLIQUE DE CALIBRAÇÃO E ATALHO TAB
-- =====================================================================
UserInputService.InputChanged:Connect(function(input)
    if not ScreenGui.Parent then return end
    if calibrandoChave and input.UserInputType == Enum.UserInputType.MouseMovement then
        local pos = UserInputService:GetMouseLocation()
        MiraFrame.Position = UDim2.new(0, pos.X, 0, pos.Y)
    end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not ScreenGui.Parent then return end
    if not gameProcessed and input.KeyCode == Enum.KeyCode.Tab then
        if UserInputService:GetFocusedTextBox() then return end
        if ScreenGui:GetAttribute("HealBusy") then return end
        MainFrame.Visible=not MainFrame.Visible
        if MainFrame.Visible and Save.visual.fit then Save.visual.fit() end
        return
    end

    if calibrandoChave and input.UserInputType == Enum.UserInputType.MouseButton1 then
        local mousePos = UserInputService:GetMouseLocation()

        local fPos = MainFrame.AbsolutePosition
        local fSize = MainFrame.AbsoluteSize
        if MainFrame.Visible
            and mousePos.X >= fPos.X and mousePos.X <= (fPos.X + fSize.X)
            and mousePos.Y >= fPos.Y and mousePos.Y <= (fPos.Y + fSize.Y) then
            return
        end

        local cam = Workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)

        local chaveSalva = calibrandoChave
        calibrandoChave = nil
        MiraFrame.Visible = false

        local guiCapturado, corCapturada = detectarGuiNoPonto(mousePos.X, mousePos.Y)
        local pt = Pontos[chaveSalva]
        pt.rx = mousePos.X / math.max(1, vp.X)
        pt.ry = mousePos.Y / math.max(1, vp.Y)
        pt.cor = corCapturada
        pt.inst = guiCapturado
        pt.classe = guiCapturado and guiCapturado.ClassName or nil
        pt.nomeInst = guiCapturado and guiCapturado.Name or nil
        pt.caminho = guiCapturado and guiCapturado:GetFullName() or nil
        pt.assinaturaControle = assinaturaControle(mousePos.X, mousePos.Y)
        golpesSemPP[chaveSalva] = nil

        if AtualizarLinhasUI[chaveSalva] then
            AtualizarLinhasUI[chaveSalva]()
        end

        Save.solicitar()
        atualizarStatus(string.format("%s salvo (%.2f, %.2f)", pt.nome, pt.rx, pt.ry))
    end
end)

local minimizado = false
MinBtn.MouseButton1Click:Connect(function()
    minimizado = not minimizado
    if minimizado then
        TabBar.Visible = false
        StatusCard.Visible = false
        for _, page in pairs(Pages) do page.Visible = false end
        tween(MainFrame, 0.25, { Size = UDim2.new(0, LARGURA_HUB, 0, 44) })
        MinBtn.Text = "+"
    else
        local t = tween(MainFrame, 0.28, { Size = UDim2.new(0, LARGURA_HUB, 0, ALTURA_HUB) })
        MinBtn.Text = "-"
        t.Completed:Connect(function()
            if not minimizado then
                TabBar.Visible = true
                StatusCard.Visible = true
                selecionarAba(Save.aba)
            end
        end)
    end
end)

-- =====================================================================
-- LEITURA DE TEXTOS, DETECÇÃO DE BATALHA E MOVIMENTO NO MATO
-- =====================================================================
local function lerTextosVisiveis()
    local lista = {}
    for _, desc in ipairs(PlayerGui:GetDescendants()) do
        if not desc:IsDescendantOf(ScreenGui) then
            if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and desc.Text ~= "" then
                if estaVisivel(desc) and desc.TextTransparency < 1 then
                    table.insert(lista, string.lower(desc.Text))
                end
            end
        end
    end
    return table.concat(lista, " ")
end

local function verificarSinaisDeBatalha(textoTela, fightVis, golpe1Vis, bagVis)
    if fightVis or golpe1Vis or bagVis then
        return true
    end

    local palavrasBatalha = {
        "fight", "cancel", "opposing team", "your team", "turn ",
        "wild ", "appeared", "used ", "fainted", "super effective",
        "not very effective", "critical hit", "gained ", "exp", "lv.",
        "summary", "switch"
    }
    for _, termo in ipairs(palavrasBatalha) do
        if string.find(textoTela, termo, 1, true) then
            return true
        end
    end

    local cam = Workspace.CurrentCamera
    if cam and cam.CameraType == Enum.CameraType.Scriptable then
        return true
    end

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and (hum.WalkSpeed <= 1 or hum.PlatformStand) then
        return true
    end

    return false
end

local function corParecidaMato(cor)
    local r = math.floor(cor.R * 255)
    local g = math.floor(cor.G * 255)
    local b = math.floor(cor.B * 255)
    return (r >= 0 and r <= 55)
        and (g >= 55 and g <= 165)
        and (b >= 10 and b <= 85)
        and ((g - r) >= 45)
        and ((g - b) >= 25)
end

local cacheMato = {tempo=-math.huge, parte=nil, pos=nil}
local function encontrarMatoMaisProximo(hrpPos)
    -- Cache misses too; otherwise every tick in a cave scans all of Workspace.
    if cacheMato.pos and (cacheMato.pos-hrpPos).Magnitude<12 and os.clock()-cacheMato.tempo<4 then
        if not cacheMato.parte then return nil end
        if cacheMato.parte.Parent then return cacheMato.parte,(cacheMato.parte.Position-hrpPos).Magnitude end
    end
    local melhorParte = nil
    local menorDist = 250
    local melhorScore = math.huge

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Transparency < 1 then
            local nomeLow = string.lower(obj.Name)
            local ehMato = string.find(nomeLow, "grass", 1, true)
                or string.find(nomeLow, "tall", 1, true)
                or string.find(nomeLow, "bush", 1, true)
            local corMato=corParecidaMato(obj.Color)

            if (ehMato or corMato) and obj.Size.X >= 1.5 and obj.Size.Z >= 1.5 then
                local dist = (obj.Position - hrpPos).Magnitude
                local score=dist+(ehMato and 0 or 100)
                if dist < 250 and score < melhorScore then
                    melhorScore=score
                    menorDist = dist
                    melhorParte = obj
                end
            end
        end
    end
    cacheMato.tempo,cacheMato.parte,cacheMato.pos=os.clock(),melhorParte,hrpPos
    return melhorParte, menorDist
end

-- V57: manter um destino por vez e observar deslocamento real no mapa.
Auto.mapWalk={}
function Auto.mapDecision(w,now,distance,moved,valid)
    if moved then w.lastProgress=now; w.retries=0 end
    w.lastProgress=w.lastProgress or now
    if not valid then return "new" end
    if distance<=1.5 then return "new" end
    if now-w.lastProgress>=10 then
        w.retries=(w.retries or 0)+1; w.lastProgress=now
        return w.retries>=3 and "pause" or "retry"
    end
    if now-(w.sent or 0)>=4 then return "send" end
    return "wait"
end
-- V57: patrulha local limitada, sem presumir que todo piso tem encontros.
function Auto.localEncounterTarget(w,hrp)
    local origin=hrp.Position
    if not Auto.encounterAnchor or (Auto.encounterAnchor-origin).Magnitude>35 then Auto.encounterAnchor=origin end
    local anchor=Auto.encounterAnchor
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={LocalPlayer.Character}
    params.RespectCanCollide=true
    for i=1,24 do
        Auto.encounterStep=((Auto.encounterStep or 0)%8)+1
        local a=Auto.encounterStep*math.pi/4
        local base=i<=8 and anchor or origin
        local radius=i<=8 and 8 or (i<=16 and 5 or 3)
        local flat=base+Vector3.new(math.cos(a)*radius,0,math.sin(a)*radius)
        if (flat-anchor).Magnitude>15 then continue end
        local floor=Workspace:Raycast(flat+Vector3.new(0,3,0),Vector3.new(0,-12,0),params)
        if floor and floor.Normal.Y>.65 and floor.Material~=Enum.Material.Water and math.abs(floor.Position.Y-origin.Y)<6 then
            local delta=Vector3.new(flat.X-origin.X,0,flat.Z-origin.Z)
            if delta.Magnitude>2 and not Workspace:Raycast(origin,delta,params) then
                local safe=true
                for j=1,3 do
                    local probe=origin+delta*(j/4)
                    local ground=Workspace:Raycast(probe+Vector3.new(0,2,0),Vector3.new(0,-9,0),params)
                    if not ground or ground.Material==Enum.Material.Water or ground.Normal.Y<.55 or math.abs(ground.Position.Y-floor.Position.Y)>4 then safe=false; break end
                end
                if safe then return Vector3.new(flat.X,floor.Position.Y,flat.Z) end
            end
        end
    end
end
local function patrulharMato(humanoid, hrp)
    if emBatalhaConfirmada then Auto.mapWalk={}; return end
    local now=os.clock()
    local w=Auto.mapWalk
    if w.root~=hrp then w={root=hrp,lastProgress=now}; Auto.mapWalk=w end
    if humanoid.Health<=0 or humanoid.WalkSpeed<=1 or hrp.Anchored or humanoid.PlatformStand then
        Auto.mapWalk={}; atualizarStatus("Mapa | movimento indisponivel"); return
    end
    local moved=w.position and (Vector3.new(hrp.Position.X,0,hrp.Position.Z)-w.position).Magnitude>=1
    if not w.position or moved then w.position=Vector3.new(hrp.Position.X,0,hrp.Position.Z) end
    local valid=w.target~=nil and ((w.mode=="local" and (Config.FarmSemMato or Config.ForcarCaverna)) or (w.mode=="grass" and not Config.ForcarCaverna and w.part~=nil and w.part.Parent~=nil))
    local distance=valid and (Vector3.new(hrp.Position.X,0,hrp.Position.Z)-Vector3.new(w.target.X,0,w.target.Z)).Magnitude or math.huge
    local action=Auto.mapDecision(w,now,distance,moved,valid)
    if action=="pause" then
        Auto.guardPause("sem deslocamento no mapa; confira obstaculo ou controle do personagem")
        Auto.mapWalk={}; return
    end
    if action=="retry" then cacheMato.tempo=-math.huge; w.target=nil; w.part=nil; action="new" end
    if action=="new" then
        if now<(w.nextSearch or 0) then return end
        w.nextSearch=now+.6
        local mato,dist
        if not Config.ForcarCaverna then mato,dist=encontrarMatoMaisProximo(hrp.Position) end
        if not mato then
            if not (Config.FarmSemMato or Config.ForcarCaverna) then atualizarStatus("Mapa | sem mato reconhecido"); return end
            w.mode="local"; w.part=nil; w.target=Auto.localEncounterTarget(w,hrp)
            if not w.target then w.nextSearch=now+2; atualizarStatus("Mapa | sem piso seguro; nova busca em 2s"); return end
            humanoid:MoveTo(w.target); w.sent=now; w.lastProgress=now
            atualizarStatus("Mapa | patrulha local sem mato"); return
        end
        w.mode="grass"; w.part=mato
        if dist>6 then w.target=mato.Position
        else
            local offsets={Vector3.new(3,0,3),Vector3.new(-3,0,3),Vector3.new(-3,0,-3),Vector3.new(3,0,-3)}
            passoPatrulha=(passoPatrulha % #offsets)+1
            w.target=mato.Position+offsets[passoPatrulha]
        end
        w.lastProgress=now
        action="send"
    end
    if action=="send" then humanoid:MoveTo(w.target); w.sent=now end
    atualizarStatus((w.mode=="local" and "Mapa | caverna / piso " or "Mapa | patrulha ")..(w.retries and w.retries>0 and ("| tentativa "..w.retries) or "ativa"))
end


-- V28: decide antes de atacar; nao exige nome completo do adversario.
function Auto.opponentKey(v)
    if not v.foeTypes then return nil end
    return (v.foeName or "?").."|"..table.concat(v.foeTypes,"/")
end
function Auto.betterReserve(risk,off,oldRisk,oldOff)
    return risk~=nil and oldRisk~=nil and (risk<oldRisk or (risk==oldRisk and risk<=1 and off and oldOff and off>oldOff))
end
function Auto.maybeOpenPPTeam(v)
    local st=Auto.strategy
    if not Config.AutoTroca or not Config.TrocaSemPP or not Config.AutoBatalha or st.request or st.verify or Auto.pending then return false end
    if v.hpState=="dead" or not v.menu then st.ppObservation=nil; return false end
    local reason=Auto.ppExhaustion(v)
    local own=Auto.nameKey(v.ownName) or v.ownName
    if not reason or not own or Auto.noReserve(v) then st.ppObservation=nil; return false end
    local attempt="pp|"..own..(reason~="zero" and ("|"..reason.."|"..(Auto.opponentKey(v) or "?")) or "")
    if st.attempted[attempt] then
        st.ppObservation=nil
        -- V45: inclusive PP zero deve devolver controle ao combate.
        return false
    end
    if not st.ppObservation or st.ppObservation.own~=own or st.ppObservation.reason~=reason then
        st.ppObservation={own=own,reason=reason,time=os.clock()}
        return true
    end
    if os.clock()-st.ppObservation.time<(reason=="unreadable" and 1.5 or .6) or os.clock()<st.nextTry then
        atualizarStatus(reason=="unreadable" and "PP ilegivel | confirmando leitura antes da troca" or "Confirmando falta de ataques")
        return true
    end
    if reason=="zero" then st.exhausted[own]=reason end
    if reason=="zero" then Auto.sessionEmpty[own]="zero" end
    st.request={mode="pp",reason=reason,ownKey=own,attempt=attempt,own=v.ownName,foe=v.foeTypes,time=os.clock()}
    st.ppObservation=nil
    atualizarStatus(reason=="zero" and "PP esgotado | buscando reserva" or (reason=="unreadable" and "PP ilegivel | buscando reserva" or "Golpes indisponiveis | buscando reserva"))
    return true
end
function Auto.xpRequest(v)
    local st=Auto.strategy
    local target=Auto.nameKey(Config.XPTarget)
    if not Config.XPFocus or not target or target=="" or not Config.AutoTroca or not Config.TrocaEstrategica or not Config.AutoBatalha then return false end
    if not v.menu or v.hpState~="alive" or not v.foeTypes or not v.ownName or st.request or st.verify or st.xpSeen or st.xpAttempt or Auto.noReserve(v) or os.clock()<st.nextTry then return false end
    if Auto.nameKey(v.ownName)==target then st.xpSeen=true; return false end
    st.xpAttempt=true
    st.request={mode="xp",attempt="xp|"..target,own=v.ownName,foe=v.foeTypes,target=target,time=os.clock()}
    atualizarStatus("XP | procurando "..Config.XPTarget)
    return true
end
function Auto.maybeOpenTeam(v)
    local st=Auto.strategy
    if not Config.AutoTroca or not Config.TrocaEstrategica or st.request or st.count>=4 or os.clock()<st.nextTry then return false end
    if v.hpState~="alive" or not v.ownTypes or not v.foeTypes or Auto.noReserve(v) then return false end
    local key=Auto.opponentKey(v)
    local risk=Auto.threat(v.foeTypes,v.ownTypes)
    local ownKey=Auto.nameKey(v.ownName) or (v.ownName or table.concat(v.ownTypes,"/"))
    local attempt=key and (key.."|"..ownKey)
    local weakMoves=false
    if Config.XPFocus and Auto.nameKey(v.ownName)==Auto.nameKey(Config.XPTarget) and risk and risk<=1 and (not v.hpRatio or v.hpRatio>.35) then return false end
    if v.menu then
        local known,unknown,best=0,0,0
        for _,r in pairs(v.cards) do
            if r.pp~=0 and not Auto.statusMoves[Auto.nameKey(r.name) or ""] then
                if r.effect==nil then unknown=unknown+1 else known=known+1; best=math.max(best,r.effect) end
            end
        end
        weakMoves=known>0 and unknown==0 and best<1
    end
    local critical=Config.SmartBattle and v.hpRatio and v.hpRatio<=.25 and risk and risk>=1
    if not attempt or st.attempted[attempt] or not risk or (risk<2 and not weakMoves and not critical) then return false end
    st.request={mode="strategy",key=key,attempt=attempt,own=v.ownName,ownTypes=v.ownTypes,foe=v.foeTypes,risk=risk,off=Auto.offense(v.ownTypes,v.foeTypes),weakMoves=weakMoves,critical=critical,time=os.clock()}
    atualizarStatus((weakMoves and "Golpes resistidos" or "Desvantagem "..risk.."x").." | procurando reserva")
    return true
end
-- Reconhece Switch pelo nome do controle ou pelo rotulo (inclusive fonte sprite).
-- Nao usa coordenadas calibradas, nem clica num botao desconhecido.
-- V29: procura rotulos individuais (nao o maior texto de um container),
-- inclusive quando o texto e a area clicavel sao objetos irmaos.
function Auto.switchControl(root, chosen)
    if not Auto.visible(root) or not chosen then return nil end
    local slot=root:FindFirstChild("Slot"..chosen.i)
    local card=slot and slot:FindFirstChild("Slot")
    if not Auto.visible(card) then return nil end
    local cr=Auto.rect(card)
    local bottom=cr.y+cr.h/2
    local function near(r)
        return r and r.x>=cr.x-cr.w*.55 and r.x<=cr.x+cr.w*.55
            and r.y>=bottom-cr.h*.32 and r.y<=bottom+cr.h*.48
            and r.w<=cr.w*.90 and r.h<=cr.h*.65
    end
    local function key(t) return tostring(t or ""):lower():gsub("[%s_%-]","") end
    local function kind(t)
        t=key(t)
        if t=="switch" or t=="switchbutton" or t=="btnswitch" or t=="switchbtn" or t=="sendout" then return "switch" end
        if t=="summary" or t=="summarybutton" or t=="btnsummary" or t=="summarybtn" then return "summary" end
        if t:find("?",1,true) and #t:gsub("%?", "")>=4 then
            for _,word in ipairs({"switch","summary"}) do
                if #word==#t then
                    local ok=true
                    for i=1,#word do if t:sub(i,i)~="?" and t:sub(i,i)~=word:sub(i,i) then ok=false; break end end
                    if ok then return word end
                end
            end
        end
    end
    local buttons,labels,groups={},{},{}
    local function label(o,k)
        if k and Auto.visible(o) then
            local r=Auto.rect(o)
            if near(r) then labels[#labels+1]={r=r,k=k} end
        end
    end
    -- Busca tambem na camada MainGui: a caixa flutuante pode ser irma do PartyBackdrop.
    local scope=PlayerGui
    for _,o in ipairs(scope:GetDescendants()) do
        local layer=o:FindFirstAncestorOfClass("ScreenGui")
        if layer and layer~=ScreenGui and layer.Name~="SwitchDiagnosticGuided" and layer.Name~="BattleDiagnosticReadOnly" and layer.Name~="SwitchProbeV2" and Auto.visible(o) then
            if o:IsA("GuiButton") and o.Active and o.Interactable then
                local r=Auto.rect(o)
                if near(r) then buttons[#buttons+1]=r end
            end
            label(o,kind(o.Name))
            if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.TextTransparency<1 then label(o,kind(o.Text)) end
            if o:IsA("ImageLabel") and tonumber(o.Name) and o.ImageTransparency<.99 then
                local g=groups[o.Parent] or {}; groups[o.Parent]=g; g[#g+1]=o
            end
        end
    end
    for parent,g in pairs(groups) do
        table.sort(g,function(a,b) return tonumber(a.Name)<tonumber(b.Name) end)
        if #g==6 or #g==7 then
            local chars={}; local valid=true
            for i,o in ipairs(g) do
                if tonumber(o.Name)~=i then valid=false; break end
                chars[i]=Auto.glyphs[Auto.signature(o) or ""] or "?"
            end
            if valid then label(parent,kind(table.concat(chars))) end
        end
    end
    local function contains(r,x,y)
        return math.abs(r.x-x)<=r.w/2+3 and math.abs(r.y-y)<=r.h/2+3
    end
    local function buttonFor(l)
        local best,score=nil,math.huge
        for _,r in ipairs(buttons) do
            if contains(r,l.x,l.y) then
                local d=math.abs(r.x-l.x)+math.abs(r.y-l.y)
                if d<score then best,score=r,d end
            end
        end
        return best
    end
    local summary=nil
    local exact=nil
    for _,l in ipairs(labels) do
        if l.k=="summary" then summary=buttonFor(l.r) or l.r end
        if l.k=="switch" then
            local r=buttonFor(l.r) or l.r
            if not exact or (r.o:IsA("GuiButton") and not exact.o:IsA("GuiButton")) then exact=r end
        end
    end
    if exact and (not summary or exact.x>summary.x+8) then return exact end
    -- Se apenas Summary foi decodificado, Switch e o unico botao adjacente
    -- a direita no mesmo nivel, dentro da faixa do card selecionado.
    if summary then
        local right=nil
        for _,r in ipairs(buttons) do
            if r.x>summary.x+cr.w*.10 and math.abs(r.y-summary.y)<cr.h*.10
                and r.w>=cr.w*.12 and r.w<=cr.w*.55 and r.h>=cr.h*.10 and r.h<=cr.h*.45 then
                if right then return nil,true end
                right=r
            end
        end
        if right then return right end
    end
    -- Sem rotulo confiavel: aceita somente um par de botoes da equipe,
    -- lado a lado abaixo do card, com dimensoes compativeis com Summary/Switch.
    local pair={}
    for _,r in ipairs(buttons) do
        if r.o:IsDescendantOf(root) and r.w>=cr.w*.20 and r.w<=cr.w*.52
            and r.h>=cr.h*.15 and r.h<=cr.h*.40 and r.y>=bottom-cr.h*.10
            and r.y<=bottom+cr.h*.32 then pair[#pair+1]=r end
    end
    if #pair==2 then
        table.sort(pair,function(a,b) return a.x<b.x end)
        local l,r=pair[1],pair[2]
        if l.x<cr.x and r.x>cr.x and math.abs(l.y-r.y)<cr.h*.08
            and math.abs(l.h-r.h)<cr.h*.10 and r.x-l.x>=(l.w+r.w)*.45 then return r end
    end
    return nil,summary~=nil
end
-- V33: never assume a card is selected just because a click was sent.
-- Find a point on the control which is not covered by our own menu.
function Auto.partyClickPoint(r,panel,viewport)
    for _,d in ipairs({{0,0},{.38,0},{-.38,0},{0,.35},{0,-.35},{.38,.35},{-.38,.35},{.38,-.35},{-.38,-.35}}) do
        local x,y=r.x+r.w*d[1],r.y+r.h*d[2]
        local covered=panel and x>=panel.x-3 and x<=panel.x+panel.w+3 and y>=panel.y-3 and y<=panel.y+panel.h+3
        if not covered and x>=2 and y>=2 and x<viewport.X-2 and y<viewport.Y-2 then
            return {o=r.o,x=x,y=y,w=r.w,h=r.h}
        end
    end
end
function Auto.partyClick(r)
    if not r or not Auto.visible(r.o) then return false end
    local panel=nil
    if MainFrame.Visible then
        local p,z=MainFrame.AbsolutePosition,MainFrame.AbsoluteSize
        panel={x=p.X,y=p.Y,w=z.X,h=z.Y}
    end
    local vp=Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
    local point=Auto.partyClickPoint(Auto.rect(r.o),panel,vp)
    if not point and MainFrame.Visible then
        MainFrame.Visible=false
        local ok,result=pcall(function()
            task.wait(.08)
            if not Auto.visible(r.o) then return false end
            local fresh=Auto.partyClickPoint(Auto.rect(r.o),nil,vp)
            return fresh and Auto.click(fresh) or false
        end)
        if MainFrame.Parent then MainFrame.Visible=true end
        return ok and result or false
    end
    return point and Auto.click(point) or false
end
-- V36: a etapa depende da tela observada, nunca do retorno do clique.
function Auto.openStage(v)
    if v.party then return "party" end
    if v.bag then return "wait" end
    if v.menu then return "cancel" end
    if v.monster then return "monster" end
    return "wait"
end
function Auto.openStep(v,req,now,send)
    local stage=Auto.openStage(v)
    if stage=="party" then return "party" end
    if now-req.time>22 then return "timeout" end
    if stage~=req.stage then
        req.stage=stage; req.tries=0; req.nextClick=now+.20
    end
    if stage=="wait" then return "wait" end
    local control=stage=="cancel" and v.cancel or v.monster
    -- Nao usar Monster enquanto o menu de ataques ainda estiver presente.
    if stage=="cancel" then control=v.cancel end
    if not control then return "wait" end
    if now<(req.nextClick or 0) then return "waiting" end
    if (req.tries or 0)>=5 then return "timeout" end
    req.tries=(req.tries or 0)+1
    req.nextClick=now+1.15
    local ok=send(control)
    return ok and "sent" or "blocked"
end
function Auto.driveTeamOpen()
    local st=Auto.strategy
    local req=st.request
    if not req then return false end
    if not Config.FarmAtivo or not Config.AutoTroca or (req.mode=="pp" and not Config.TrocaSemPP) or ((req.mode=="strategy" or req.mode=="xp") and not Config.TrocaEstrategica) then
        st.request=nil; return false
    end
    local v=Auto.get(true)
    local state=Auto.openStep(v,req,os.clock(),Auto.partyClick)
    Auto.cache=nil
    if state=="timeout" then
        if req.attempt then st.attempted[req.attempt]=true end
        st.request=nil; st.nextTry=os.clock()+3
        atualizarStatus("Equipe nao abriu | "..tostring(req.stage).." | nova tentativa em 3s")
    elseif state=="party" then
        atualizarStatus("Equipe aberta | selecionando reserva")
    else
        atualizarStatus("Troca "..req.mode.." | "..tostring(req.stage).." | "..state.." ("..tostring(req.tries or 0).."/5)")
    end
    return true
end
function Auto.teamSwitch(view)
    local root=view.partyRoot
    if not Auto.visible(root) then return false end
    local st=Auto.strategy
    if os.clock()<st.nextTry then return false end
    st.nextTry=os.clock()+.8
    local req=st.request
    if st.returnTeam then
        local close=Auto.nativeButton(root:FindFirstChild("CancelButton"))
        if not close then st.returnTeam=nil
        elseif os.clock()>=(st.returnTeamNext or 0) and (st.returnTeamTries or 0)<5 then
            st.returnTeamTries=(st.returnTeamTries or 0)+1; st.returnTeamNext=os.clock()+1
            Auto.partyClick(close); Auto.cache=nil
            return false
        else atualizarStatus("Voltando da equipe | aguardando fechamento"); return false end
    end
    local field=st.lastField or {}
    local currentRaw=view.ownName or (req and req.own) or st.death or field.name
    if currentRaw=="?" then currentRaw=field.name end
    local current=Auto.nameKey(currentRaw)
    local foe=view.foeTypes or (req and req.foe) or field.foe
    local vivos,estados,slots={},{},{}
    local currentDead=false
    for i=1,6 do
        local slot=root:FindFirstChild("Slot"..i)
        local card=slot and slot:FindFirstChild("Slot")
        local r=Auto.nativeButton(card)
        local raw=card and Auto.read(card:FindFirstChild("HealthContainer"))
        local state,n=Auto.hpFromGui(card,raw)
        local nome=card and Auto.read(card:FindFirstChild("NameContainer"))
        local types=Auto.reserveTypes(nome,card)
        local k=Auto.nameKey(nome)
        local isCurrent=currentRaw~=nil and (nome==currentRaw or (current~=nil and k==current))
        if isCurrent and state=="dead" then currentDead=true end
        estados[i]=state=="dead" and "0 HP" or (state=="alive" and "Vivo" or "?")
        local hp,maxhp=Auto.numberPair(raw)
        slots[i]={r=r,i=i,name=nome,hp=n or 0,ratio=hp and maxhp and maxhp>0 and hp/maxhp or nil,state=state,current=isCurrent,key=k or nome,risk=Auto.threat(foe,types),off=Auto.offense(types,foe)}
        if Config.SmartBattle then slots[i].off=Auto.reserveOff(slots[i],foe) end
        if k and state then Auto.observedParty[k]={name=nome,state=state,time=os.clock()} end
    end
    Auto.partySnapshot={time=os.clock(),slots={}}
    for i,c in ipairs(slots) do
        if c.name and c.name~="" and c.state then
            Auto.partySnapshot.slots[i]={key=c.key,state=c.state,ratio=c.ratio,current=c.current}
        end
    end
    atualizarEquipeUI(estados)
    local cancel=Auto.nativeButton(root:FindFirstChild("CancelButton"))
    -- A tela obrigatoria nao apresenta Cancel utilizavel. Exigir contexto de batalha.
    local forced=not cancel and (view.active or emBatalhaConfirmada) and (view.foeTypes~=nil or Auto.healthVisible(view.foe) or field.name~=nil)
    local mandatory=view.hpState=="dead" or st.death~=nil or currentDead or field.hp=="dead" or forced or (req and req.mode=="death")
    if mandatory then st.death=currentRaw or st.death or "?" end
    local ppSwap=not mandatory and req~=nil and req.mode=="pp" and Config.TrocaSemPP
    local xp=not mandatory and req~=nil and req.mode=="xp" and Config.XPFocus and Config.TrocaEstrategica
    local strategic=not mandatory and req~=nil and req.mode=="strategy" and Config.TrocaEstrategica
    if not mandatory and not strategic and not ppSwap and not xp then
        atualizarStatus("Equipe opcional | sem motivo de troca confirmado")
        return false
    end
    for i=1,6 do
        local c=slots[i]
        local eligible=c.r and c.state=="alive" and not c.current
        c.empty=st.exhausted[c.key or ""]~=nil
        if ppSwap or strategic or xp then eligible=eligible and not c.empty and not st.unreadable[c.key or ""] end
        if xp then eligible=eligible and c.key==req.target and c.risk~=nil and c.risk<=1 and c.ratio~=nil and c.ratio>=.45 end
        if strategic then eligible=eligible and (Auto.betterReserve(c.risk,c.off,req.risk,req.off) or (req.weakMoves and c.risk~=nil and c.risk<=req.risk and c.off and c.off>1) or (req.critical and c.risk and c.risk<=req.risk and c.ratio and c.ratio>=.65)) end
        if eligible then vivos[#vivos+1]=c end
    end
    table.sort(vivos,function(a,b)
        if a.empty~=b.empty then return not a.empty end
        local ar,br=a.risk or 8,b.risk or 8
        if ar~=br then return ar<br end
        local ao,bo=a.off or -1,b.off or -1
        if ao~=bo then return ao>bo end
        if Config.SmartBattle and a.ratio and b.ratio and a.ratio~=b.ratio then return a.ratio>b.ratio end
        if a.hp~=b.hp then return a.hp>b.hp end
        return a.i<b.i
    end)
    if #vivos==0 then
        if strategic or ppSwap or xp then
            local cancel=Auto.nativeButton(root:FindFirstChild("CancelButton"))
            if cancel and Auto.partyClick(cancel) then
                if req.attempt then st.attempted[req.attempt]=true end
                local otherAlive=false
                for _,c in ipairs(slots) do if not c.current and c.state=="alive" then otherAlive=true; break end end
                if ppSwap or not otherAlive then
                    st.noReserve=current or currentRaw; st.lastFightTries=0; st.lastFightNext=0
                end
                st.request=nil; st.selected=nil; st.selectionWait=nil
                st.returnTeam=true; st.returnTeamNext=os.clock()+.8; st.returnTeamTries=1
                Auto.cache=nil
            end
            atualizarStatus(xp and "XP | alvo indisponivel ou risco alto" or (ppSwap and "Sem reserva viva com PP possivel" or "Nenhuma reserva mais segura | mantendo Pokemon"))
        else
            local cancel=Auto.nativeButton(root:FindFirstChild("CancelButton"))
            if not mandatory and view.hpState~="dead" and cancel and Auto.partyClick(cancel) then
                st.request=nil; st.noReserve=current or currentRaw; st.returnTeam=true; st.returnTeamTries=1; st.returnTeamNext=os.clock()+1; Auto.cache=nil
                atualizarStatus("Sem reservas | voltando ao combate")
            else atualizarStatus("Nenhuma reserva viva confirmada") end
        end
        return false
    end
    local chosen=vivos[1]
    local function sent()
        st.verify={name=chosen.name,old=currentRaw,i=chosen.i,strategic=strategic,time=os.clock(),attempt=req and req.attempt,request=req,mandatory=mandatory}
        st.request=nil; st.nextTry=os.clock()+2; Auto.reset(); Auto.cache=nil
        atualizarStatus("Aguardando confirmar entrada de "..(chosen.name or ("slot "..chosen.i)))
        return true
    end
    -- A visible Switch is proof of selection, a stored flag is not.
    local function stillValid()
        return Config.FarmAtivo and Config.AutoTroca and ScreenGui.Parent and Auto.visible(root)
            and (not strategic or Config.TrocaEstrategica) and (not ppSwap or Config.TrocaSemPP) and (not xp or Config.XPFocus)
    end
    local function confirm()
        if not stillValid() then return false end
        local sw,selectionVisible=Auto.switchControl(root,chosen)
        if sw then
            if Auto.partyClick(sw) then st.selected=nil; return sent(),true end
            return false,true
        end
        return false,selectionVisible==true
    end
    local confirmed,selectionVisible=confirm()
    if confirmed then return true end
    if selectionVisible then
        local now=os.clock()
        if not st.selectionWait or st.selectionWait.slot~=chosen.i then st.selectionWait={slot=chosen.i,time=now} end
        st.nextTry=now+.5
        atualizarStatus("Reserva selecionada | aguardando Switch visivel")
        return false
    end
    st.selectionWait=nil
    if not stillValid() then st.selected=nil; return false end
    atualizarStatus((mandatory and "0 HP | " or (ppSwap and "Sem PP | " or "Vantagem | ")).."Selecionando "..(chosen.name or ("slot "..chosen.i)))
    -- No confirmed Switch: reselect the card on every bounded retry, not after 60s.
    st.selected=nil
    if not Auto.partyClick(chosen.r) then return false end
    for _=1,12 do
        task.wait(.18)
        if not stillValid() then st.selected=nil; Auto.cache=nil; return false end
        local confirmed,selectionVisible=confirm()
        if confirmed then return true end
        if selectionVisible then st.selectionWait=st.selectionWait or {slot=chosen.i,time=os.clock()} end
    end
    st.nextTry=os.clock()+1.5
    atualizarStatus("Card sem Switch confirmado | tentando selecionar novamente")
    return false
end
function Auto.verifySwitch(v)
    local st=Auto.strategy
    local p=st.verify
    if not p then return false end
    if not v.party and v.ownName and (v.ownName==p.name or (not p.name and p.old and v.ownName~=p.old)) and v.ownName~=p.old and v.hpState=="alive" then
        trocasConfirmadas+=1; atualizarEquipeUI(); PP.mudarAtivo(p.i)
        if p.strategic then st.count=st.count+1 end
        if p.request and p.request.mode=="xp" then st.xpSeen=true end
        if p.attempt then st.attempted[p.attempt]=true end
        if p.request and p.request.mode=="pp" and p.request.reason~="zero" and p.request.ownKey then
            st.unreadable[p.request.ownKey]=true
        end
        st.verify=nil; st.death=nil; st.noReserve=nil; st.lastFightTries=nil; st.returnTeam=nil; st.nextTry=os.clock()+2; Auto.reset()
        atualizarStatus("Troca confirmada: "..v.ownName)
        return true
    end
    if os.clock()-p.time>8 then
        st.verify=nil; st.nextTry=os.clock()+.5
        if v.party then
            st.request=p.request
            if p.mandatory then st.death=p.old or "?" end
        end
        atualizarStatus("Troca sem confirmacao | nova leitura")
    end
    return true
end
-- =====================================================================
-- LOOP PRINCIPAL DE AUTOMAÇÃO (v14 - AUTO TROCA CORRIGIDA COM SWITCH)
-- =====================================================================
-- V43: recuperacao com perfis locais por chunk, sem chamadas de remotes.
local Heal={busy=false,hold=false,elapsed=0,manual=false,token=0,lastTick=nil}
do
local player,pg,VIM=LocalPlayer,PlayerGui,VirtualInputManager
local frame=MainFrame
local records,snapshots={},{}
local healedDialog=false
local current,entry,NEAR,COUNTER,EXIT,EXITNEXT
Save.healProfiles=Save.healProfiles or {}
local function pack(cf) return {cf:GetComponents()} end
local function unpackCF(t)
    if type(t)~="table" or #t~=12 then return nil end
    for i=1,12 do if not Save.numero(t[i],-10000000,10000000) then return nil end end
    local ok,cf=pcall(function() return CFrame.new(table.unpack(t)) end)
    return ok and cf or nil
end
local function chunk()
    local name
    for _,o in ipairs(Workspace:GetChildren()) do
        if o:IsA("Model") and o.Name:match("^chunk%d+$") then
            if name then return nil end
            name=o.Name
        end
    end
    return name
end
local function profile()
    local key=chunk()
    local p=key and Save.healProfiles[key]
    return type(p)=="table" and p or nil,key
end
local DoorRoute={}
function DoorRoute.area()
    local key=chunk()
    if key then return key end
    local names={}
    for _,o in ipairs(Workspace:GetChildren()) do
        if o:IsA("Model") and o.Name:match("^chunk%d+$") then names[#names+1]=o.Name end
    end
    table.sort(names)
    return #names>0 and table.concat(names,"+") or "@passage"
end
local function routeKey(k)
    return type(k)=="string" and (k=="@passage" or (k:match("^chunk%d+")~=nil and not k:find("[^%w+]")))
end
local function routeSteps(steps, origin)
    if type(steps)~="table" or #steps>40 or not routeKey(origin) then return nil end
    local key=origin
    for _,step in ipairs(steps) do
        if type(step)~="table" or step.fromKey~=key or not routeKey(step.toKey) or not unpackCF(step.to) then return nil end
        if step.kind=="cross" or step.kind=="door" then
            if not unpackCF(step.from) then return nil end
            if step.kind=="door" and not unpackCF(step.door) then return nil end
        elseif step.kind=="walk" then
            if step.toKey~=key then return nil end
        else return nil end
        key=step.toKey
    end
    return key
end
local function routeReady(rt, key)
    if type(rt)~="table" or rt.origin~=key or not routeKey(key) or not routeKey(rt.centerKey) or not unpackCF(rt.center) or not unpackCF(rt.originPoint) then return false end
    if type(rt.out)~="table" or type(rt.back)~="table" then return false end
    return routeSteps(rt.out,key)==rt.centerKey and routeSteps(rt.back,rt.centerKey)==key
end
local function ready(p,key)
    if Config.HealRoute then return p and routeReady(p.route,key or chunk()) end
    return p and unpackCF(p.door)~=nil and unpackCF(p.farm)~=nil
end
local function flat(v)
    local a=Vector3.new(v.X,0,v.Z)
    if a.Magnitude<.01 then return nil end
    return a.Unit
end
local function getChar()
    local c = player.Character
    if not c then return nil end
    local h = c:FindFirstChildOfClass("Humanoid")
    local r = c:FindFirstChild("HumanoidRootPart")
    if not h or not r or h.Health <= 0 then return nil end
    return c,h,r
end
local function centerLoaded() return Workspace:FindFirstChild("PokeCenter") ~= nil end
local function inside(r) return centerLoaded() and entry~=nil and (r.Position-entry).Magnitude<100 end
local function outside(r) return not centerLoaded() and current~=nil and chunk()==current.key end
local function visible(o)
    if not o then return false end
    while o and o~=pg do
        if o:IsA("GuiObject") and not o.Visible then return false end
        if o:IsA("LayerCollector") and not o.Enabled then return false end
        o=o.Parent
    end
    return o==pg
end
local function freeToMove()
    local main=pg:FindFirstChild("MainGui")
    local front=pg:FindFirstChild("FrontGui")
    if not main or not visible(main:FindFirstChild("Menu")) then return false end
    for _,name in ipairs({"BattleGui","PartyBackdrop","BagBackdrop"}) do
        if visible(main:FindFirstChild(name)) then return false end
    end
    return not (front and (visible(front:FindFirstChild("ChatBox")) or visible(front:FindFirstChild("YesOrNoPrompt"))))
end
local page=Pages.Cura
legenda(page,0,"AUTO HEAL | pontos por mapa",24)
criarToggle("Cura automatica por tempo", "AutoHeal",1,false,page)
local hint=legenda(page,2,"Cura simples: marque porta e retorno no mesmo mapa. Para usar tunel/outro mapa, grave a Rota Manual abaixo, com Farm Geral desligado.",66)
local points=legenda(page,3,"",50)
local timer=legenda(page,4,"",28)
local status=legenda(page,5,"Aguardando configuracao.",58)
local function log(message)
    status.Text=message
    atualizarStatus("Cura | "..message)
    local _,_,r=getChar()
    local p=r and r.Position
    table.insert(records,{t=os.clock(),message=message,chunk=chunk(),center=centerLoaded(),position=p and {p.X,p.Y,p.Z} or nil})
    if #records>150 then table.remove(records,1) end
end
local function valid(my,c)
    return ScreenGui.Parent~=nil and Heal.busy and Heal.token==my and player.Character==c and (not Heal.wasFarm or Config.FarmAtivo) and (Heal.isManual or (Heal.isNeed and Config.HealNeed) or Config.AutoHeal)
end
local function btn(order,text,fn)
    local b=Instance.new("TextButton",page)
    b.LayoutOrder=order; b.Size=UDim2.new(1,0,0,32); b.Text=text; b.TextSize=12; b.Font=Enum.Font.GothamSemibold
    b.TextColor3=Tema.TextoClaro; b.BackgroundColor3=Tema.BgCard; b.BorderSizePixel=0
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
    b.Activated:Connect(fn); return b
end
local function mark(field)
    if Heal.busy or Config.FarmAtivo or calibrandoChave then log("Desligue Farm Geral antes de marcar."); return end
    local c,_,r=getChar(); local p,key=profile()
    if not c or not key or centerLoaded() or not freeToMove() then log("Abra o mapa correto e feche dialogos antes de marcar."); return end
    p=p or {}; Save.healProfiles[key]=p
    if field=="door" and not flat(r.CFrame.LookVector) then log("Olhe em direcao a porta."); return end
    p[field]=pack(r.CFrame)
    p.counter=nil; p.exit=nil
    Save.solicitar(); log("Ponto salvo: "..field.." | "..key)
end
btn(6,"1. Marcar porta (fora, olhando para ela)",function() mark("door") end)
btn(7,"2. Marcar retorno (no mato)",function() mark("farm") end)
legenda(page,8,"Intervalo em minutos (0,25 a 720). Ex.: 15 = curar a cada 15 min de farm ativo.",36)
local field=Instance.new("TextBox",page)
field.LayoutOrder=9; field.Size=UDim2.new(1,0,0,34); field.Text=tostring(Config.HealIntervalo); field.PlaceholderText="Minutos"; field.ClearTextOnFocus=false
field.TextColor3=Tema.TextoClaro; field.BackgroundColor3=Tema.BgCard; field.Font=Enum.Font.Gotham; field.TextSize=14; field.BorderSizePixel=0
Instance.new("UICorner",field).CornerRadius=UDim.new(0,6)
local function applyInterval()
    local n=tonumber((field.Text:gsub(",",".")))
    if not Save.numero(n,.25,720) then field.Text=tostring(Config.HealIntervalo); log("Intervalo invalido: use 0,25 a 720 minutos."); return end
    Config.HealIntervalo=n; field.Text=tostring(n); Heal.elapsed=0; Heal.lastTick=nil; Save.solicitar(); log("Intervalo atualizado.")
end
field.FocusLost:Connect(applyInterval)
btn(10,"Curar agora / testar ciclo",function()
    if Heal.busy or calibrandoChave or Heal.routeDraft or Heal.doorDraft then return end
    local p=profile()
    if not ready(p) then log(Config.HealRoute and "Grave e salve a rota manual primeiro." or "Marque a porta e o retorno primeiro."); return end
    if centerLoaded() then log("Inicie o ciclo do lado de fora."); return end
    Heal.manual=true; Heal.hold=false; log("Teste solicitado; aguardando fim da batalha.")
end)
btn(11,"Cancelar cura / manter farm pausado",function()
    Heal.token=Heal.token+1; Heal.manual=false; Heal.hold=true
    local _,h,r=getChar(); if h and r and freeToMove() then h:MoveTo(r.Position) end
    log("Cancelado. Farm bloqueado ate liberar manualmente.")
end)
btn(12,"Liberar farm apos corrigir",function()
    if Heal.busy or centerLoaded() or not freeToMove() then log("Saia do centro e feche menus antes de liberar."); return end
    Heal.hold=false; Heal.elapsed=0; Heal.lastTick=nil; log("Farm liberado. Novo intervalo iniciado.")
end)
criarToggle("Cura por necessidade (equipe observada)", "HealNeed",14,false,page)
criarToggle("Cura se Pokemon ativo ficar sem PP", "HealPP",15,false,page)
legenda(page,16,"Curar quando pelo menos N Pokemon estiverem derrotados (1 a 6). So conta HP confirmado recentemente.",50)
local deadField=Instance.new("TextBox",page); deadField.LayoutOrder=17; deadField.Size=UDim2.new(1,0,0,34); deadField.Text=tostring(Config.HealDead); deadField.ClearTextOnFocus=false; deadField.TextColor3=Tema.TextoClaro; deadField.BackgroundColor3=Tema.BgCard; deadField.Font=Enum.Font.Gotham; deadField.TextSize=14; deadField.BorderSizePixel=0
Instance.new("UICorner",deadField).CornerRadius=UDim.new(0,6)
deadField.FocusLost:Connect(function() local n=tonumber(deadField.Text); if Save.numero(n,1,6) then Config.HealDead=math.floor(n); Save.solicitar() end; deadField.Text=tostring(Config.HealDead) end)
btn(13,"Exportar diagnostico da cura",function()
    local data=Save.http:JSONEncode({records=records,snapshots=snapshots,dialogueCompleted=healedDialog})
    if type(writefile)=="function" and pcall(writefile,"Rebirth_AutoHeal_V43_"..os.time()..".json",data) then log("Diagnostico salvo.") else log("Nao foi possivel exportar.") end
end)
-- V67: gravacao manual por etapas. Nenhuma acao de viagem durante a gravacao.
local routeLabel=legenda(page,31,"Rota manual: nenhuma gravacao em andamento.",68)
legenda(page,29,"ROTA MANUAL | tunel / outro mapa",28)
criarToggle("Usar rota manual entre mapas", "HealRoute",30,false,page)
local function routeMessage(msg)
    routeLabel.Text=msg
    log(msg)
end
local function recordPosition()
    if Heal.busy or Config.FarmAtivo or calibrandoChave or Heal.doorDraft then routeMessage("Desligue Farm Geral e encerre a outra gravacao."); return nil end
    local _,_,r=getChar()
    local key=chunk()
    if not r or not routeKey(key) or centerLoaded() or not freeToMove() then
        routeMessage("Fique em uma area externa carregada e feche os dialogos."); return nil
    end
    return key,r.CFrame
end
local function draftList(d) return d.phase=="ida" and d.out or d.back end
local function draftStatus(d, text)
    routeMessage("Gravando "..d.phase.." | ida: "..#d.out.." | volta: "..#d.back.." | "..text)
end
btn(32,"1. Iniciar rota (ao lado do NPC)",function()
    local key,cf=recordPosition(); if not key then return end
    Heal.routeDraft={origin=key,originPoint=pack(cf),phase="ida",lastKey=key,lastPoint=pack(cf),out={},back={}}
    draftStatus(Heal.routeDraft,"Vá ate a entrada do tunel.")
end)
btn(33,"2. Marcar antes da passagem (olhando para ela)",function()
    local d=Heal.routeDraft; if not d then routeMessage("Inicie a gravacao primeiro."); return end
    local key,cf=recordPosition(); if not key then return end
    if d.pending then draftStatus(d,"Confirme a chegada da passagem anterior."); return end
    if key~=d.lastKey then draftStatus(d,"Mapa diferente: volte ao ultimo mapa registrado."); return end
    if #draftList(d)>=40 then draftStatus(d,"Limite de 40 etapas."); return end
    if not flat(cf.LookVector) then draftStatus(d,"Olhe de frente para a passagem."); return end
    d.pending={kind="cross",fromKey=key,from=pack(cf)}
    draftStatus(d,"Atravesse manualmente e confirme do outro lado.")
end)
btn(34,"3. Confirmar chegada do outro lado",function()
    local d=Heal.routeDraft; if not d or not d.pending then routeMessage("Marque a entrada antes de atravessar."); return end
    local key,cf=recordPosition(); if not key then return end
    local step=d.pending; local start=unpackCF(step.from)
    if not start or (key==step.fromKey and (cf.Position-start.Position).Magnitude<7) then draftStatus(d,"Chegada muito proxima da entrada; avance ou use ponto a pe."); return end
    step.toKey=key; step.to=pack(cf)
    table.insert(draftList(d),step); d.pending=nil; d.lastKey=key; d.lastPoint=pack(cf)
    draftStatus(d,"Chegada marcada. Repita 2/3 para outras passagens.")
end)
btn(35,"+ Marcar ponto a pe (corredor / curva)",function()
    local d=Heal.routeDraft; if not d then routeMessage("Inicie a gravacao primeiro."); return end
    local key,cf=recordPosition(); if not key then return end
    local last=unpackCF(d.lastPoint)
    if d.pending or key~=d.lastKey or not last then draftStatus(d,"Confirme a passagem primeiro; ponto a pe exige mesmo mapa."); return end
    local distance=(cf.Position-last.Position).Magnitude
    if distance<2 or distance>80 or #draftList(d)>=40 then draftStatus(d,"Marque pontos a cada 2 a 80 studs, no maximo 40 etapas."); return end
    table.insert(draftList(d),{kind="walk",fromKey=key,toKey=key,to=pack(cf)})
    d.lastPoint=pack(cf)
    draftStatus(d,"Ponto a pe registrado.")
end)
btn(36,"4. Marcar porta do Centro (fora, olhando para ela)",function()
    local d=Heal.routeDraft; if not d or d.phase~="ida" then routeMessage("Inicie a ida antes de marcar o Centro."); return end
    local key,cf=recordPosition(); if not key then return end
    if d.pending or key~=d.lastKey then draftStatus(d,"Confirme todas as passagens antes de marcar a porta."); return end
    if not flat(cf.LookVector) then draftStatus(d,"Olhe de frente para a porta."); return end
    d.centerKey=key; d.center=pack(cf); d.lastPoint=pack(cf); d.phase="volta"
    draftStatus(d,"Agora volte manualmente. Use 2/3 nas passagens de retorno.")
end)
btn(37,"5. Salvar rota (de volta ao NPC)",function()
    local d=Heal.routeDraft; if not d or d.phase~="volta" then routeMessage("Marque a porta do Centro primeiro."); return end
    local key,cf=recordPosition(); if not key then return end
    local origin=unpackCF(d.originPoint)
    if d.pending or key~=d.origin or key~=d.lastKey or not origin or (cf.Position-origin.Position).Magnitude>12 then
        draftStatus(d,"Volte ao local inicial do NPC e confirme todas as passagens."); return
    end
    local rt={origin=d.origin,originPoint=d.originPoint,centerKey=d.centerKey,center=d.center,out=d.out,back=d.back}
    if not routeReady(rt,key) then draftStatus(d,"Rota incompleta ou inconsistente."); return end
    local p=Save.healProfiles[key]; if type(p)~="table" then p={} end
    p.route=rt; Save.healProfiles[key]=p; Heal.routeDraft=nil
    Save.solicitar(); routeMessage("Rota salva para "..key..". Ative Usar rota manual e teste Curar agora.")
end)
btn(38,"Cancelar gravacao (manter rota anterior)",function()
    Heal.routeDraft=nil; routeMessage("Gravacao cancelada. Rota salva anterior preservada.")
end)
local function waitFor(my,c,seconds,predicate)
    local t=os.clock()
    while valid(my,c) and os.clock()-t<seconds do
        if predicate() then return true end
        task.wait(.15)
    end
    return false
end
-- Each route step starts in its recorded map. Never move to coordinates from a different map.
local function routePlace(my,c,h,r,key,cf)
    if not valid(my,c) or centerLoaded() or chunk()~=key or not freeToMove() or not cf then return false end
    h:MoveTo(r.Position); r.CFrame=cf
    local stableSince=nil
    return waitFor(my,c,3,function()
        if not centerLoaded() and chunk()==key and freeToMove() and (r.Position-cf.Position).Magnitude<5 then
            stableSince=stableSince or os.clock()
            return os.clock()-stableSince>=.5
        end
        stableSince=nil; return false
    end)
end
local function routeCross(my,c,h,r,step)
    local from,to=unpackCF(step.from),unpackCF(step.to)
    local dir=from and flat(from.LookVector)
    if not dir or not to or not routePlace(my,c,h,r,step.fromKey,from) then return false end
    local targets={4.5,9,14,20,27}
    local start=os.clock(); local nextMove=0; local ix=0; local stable=0
    while valid(my,c) and os.clock()-start<25 do
        local key=chunk()
        local arrived=not centerLoaded() and key==step.toKey and freeToMove() and (r.Position-to.Position).Magnitude<4
        if arrived then
            stable=stable+1
            if stable>=4 then h:MoveTo(r.Position); return true end
        else stable=0 end
        if not arrived and not centerLoaded() and key==step.fromKey and freeToMove() and os.clock()>=nextMove and ix<#targets then
            -- Do not continue walking using source coordinates after a position jump.
            if (r.Position-from.Position).Magnitude<=32 then
                ix=ix+1; h:MoveTo(from.Position+dir*targets[ix]); nextMove=os.clock()+1.7
            end
        end
        task.wait(.2)
    end
    return false
end
-- V67: selected door positions and pathfinding inside the corridor.
function DoorRoute.canMove(r)
    if not r or r.Anchored or centerLoaded() then return false end
    local main=pg:FindFirstChild("MainGui"); local f=pg:FindFirstChild("FrontGui")
    for _,name in ipairs({"BattleGui","PartyBackdrop","BagBackdrop"}) do
        if main and visible(main:FindFirstChild(name)) then return false end
    end
    return not (f and (visible(f:FindFirstChild("ChatBox")) or visible(f:FindFirstChild("YesOrNoPrompt"))))
end
function DoorRoute.position(o)
    if o:IsA("BasePart") then return o.Position end
    if o:IsA("Model") then return o:GetPivot().Position end
end
function DoorRoute.named(o)
    local n=o.Name:lower()
    return n=="door" or n=="rdoor" or n=="gate" or n=="entrance" or n=="exit" or n:match("^cavedoor")~=nil or n:match("^tunneldoor")~=nil
end
function DoorRoute.resolve(part)
    if not part or not part:IsA("BasePart") or not part:IsDescendantOf(Workspace) then return nil end
    local obj=part
    for _=1,5 do
        if not obj or obj==Workspace then break end
        if DoorRoute.named(obj) and DoorRoute.position(obj) then return obj end
        if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") then return nil end
        obj=obj.Parent
    end
    return part -- explicitly selected geometry, even when named Part
end
function DoorRoute.candidates(r)
    local a={}
    for _,o in ipairs(Workspace:GetDescendants()) do
        if DoorRoute.named(o) and (o:IsA("BasePart") or o:IsA("Model")) then
            local pos=DoorRoute.position(o)
            if pos and math.abs(pos.Y-r.Position.Y)<22 and (pos-r.Position).Magnitude<350 then
                local parent=o.Parent; local nested=false
                while parent and parent~=Workspace do
                    if DoorRoute.named(parent) and DoorRoute.position(parent) then nested=true; break end
                    parent=parent.Parent
                end
                if not nested then
                    local duplicate=false
                    for _,x in ipairs(a) do if (x.pos-pos).Magnitude<5 then duplicate=true; break end end
                    if not duplicate then a[#a+1]={object=o,pos=pos,d=(pos-r.Position).Magnitude} end
                end
            end
        end
    end
    table.sort(a,function(x,y) return x.d<y.d end)
    return a
end
function DoorRoute.step(obj,r,walk)
    local pos=DoorRoute.position(obj); if not pos then return nil end
    local dir=flat(pos-r.Position) or flat(r.CFrame.LookVector); if not dir then return nil end
    local approach=pos-dir*7
    local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Exclude
    ray.FilterDescendantsInstances={player.Character,obj}
    local hit=Workspace:Raycast(approach+Vector3.new(0,5,0),Vector3.new(0,-35,0),ray)
    local floor=Workspace:Raycast(r.Position,Vector3.new(0,-14,0),ray)
    local height=floor and math.clamp(r.Position.Y-floor.Position.Y,1.5,7) or 3
    local y=hit and (hit.Position.Y+height) or r.Position.Y
    if math.abs(pos.Y-r.Position.Y)<8 and math.abs(y-r.Position.Y)>7 then y=r.Position.Y end
    approach=Vector3.new(approach.X,y,approach.Z)
    local threshold=Vector3.new(pos.X,y,pos.Z)
    return {kind="door",fromKey=DoorRoute.area(),from=pack(CFrame.lookAt(approach,approach+dir)),door=pack(CFrame.lookAt(threshold,threshold+dir)),walk=walk==true,name=obj.Name}
end
function DoorRoute.closeEnough(a,b,radius)
    local delta=a-b
    return Vector3.new(delta.X,0,delta.Z).Magnitude<=radius and math.abs(delta.Y)<=6
end
function DoorRoute.walkTo(alive,h,r,target)
    if DoorRoute.closeEnough(r.Position,target,3) then return true end
    local service=game:GetService("PathfindingService")
    local path=service:CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=true,WaypointSpacing=4})
    local ok=pcall(function() path:ComputeAsync(r.Position,target) end)
    local points=ok and path.Status==Enum.PathStatus.Success and path:GetWaypoints() or nil
    if not points then
        if (r.Position-target).Magnitude>15 then return false end
        points={{Position=target}}
    end
    local deadline=os.clock()+80
    for _,wp in ipairs(points) do
        if not alive() or not DoorRoute.canMove(r) or os.clock()>deadline then return false end
        if wp.Action==Enum.PathWaypointAction.Jump then h.Jump=true end
        h:MoveTo(wp.Position)
        local t=os.clock()
        while alive() and DoorRoute.canMove(r) and not DoorRoute.closeEnough(r.Position,wp.Position,2.5) and os.clock()-t<7 and os.clock()<deadline do task.wait(.12) end
        if not alive() or not DoorRoute.closeEnough(r.Position,wp.Position,4) then return false end
    end
    return alive() and DoorRoute.closeEnough(r.Position,target,5)
end
function DoorRoute.cross(alive,h,r,step,record)
    local from,door=unpackCF(step.from),unpackCF(step.door)
    if not from or not door or DoorRoute.area()~=step.fromKey or not DoorRoute.canMove(r) then return false end
    if step.walk then
        log("Tunel | caminhando ate "..tostring(step.name))
        if not DoorRoute.walkTo(alive,h,r,from.Position) then log("Caminho do tunel bloqueado."); return false end
    else
        h:MoveTo(r.Position); r.CFrame=from; task.wait(.65)
    end
    if not alive() or DoorRoute.area()~=step.fromKey or (r.Position-from.Position).Magnitude>8 then return false end
    local dir=flat(door.LookVector); if not dir then return false end
    local previous=r.Position; local jump=false; local stableAt=nil; local lastKey=nil
    local started=os.clock(); local ix=0; local nextMove=0; local offsets={2,6,10,15,21}
    local expected=not record and unpackCF(step.to) or nil
    while alive() and os.clock()-started<28 do
        local now=os.clock(); local key=DoorRoute.area(); local pos=r.Position
        if (pos-previous).Magnitude>20 then jump=true end
        local changed=(key~=step.fromKey or jump)
        local matched=record or (key==step.toKey and expected and (pos-expected.Position).Magnitude<55)
        if changed and matched and DoorRoute.canMove(r) then
            if key~=lastKey or (pos-previous).Magnitude>1.3 then stableAt=now end
            stableAt=stableAt or now
            if now-stableAt>=1.1 then
                h:MoveTo(pos)
                if record then step.toKey=key; step.to=pack(r.CFrame) end
                log("Passagem confirmada | "..key)
                return true
            end
        else stableAt=nil end
        if not changed and DoorRoute.canMove(r) and now>=nextMove and ix<#offsets and (pos-from.Position).Magnitude<38 then
            ix=ix+1; h:MoveTo(door.Position+dir*offsets[ix]); nextMove=now+2
        end
        previous=pos; lastKey=key; task.wait(.15)
    end
    if alive() then h:MoveTo(r.Position) end
    log("Porta sem transicao confirmada | "..tostring(step.name))
    return false
end
local function routeFollow(my,c,h,r,steps,label)
    for i,step in ipairs(steps) do
        if not valid(my,c) or centerLoaded() or (step.kind=="door" and DoorRoute.area() or chunk())~=step.fromKey then log(label.." | mapa incorreto na etapa "..i); return false end
        log(label.." | etapa "..i.."/"..#steps.." ("..step.kind..")")
        local ok
        if step.kind=="door" then
            ok=DoorRoute.cross(function() return valid(my,c) end,h,r,step,false)
        elseif step.kind=="cross" then
            ok=routeCross(my,c,h,r,step)
        else
            local target=unpackCF(step.to)
            if not target or not freeToMove() or (target.Position-r.Position).Magnitude>90 then return false end
            h:MoveTo(target.Position)
            ok=waitFor(my,c,15,function() return chunk()==step.toKey and not centerLoaded() and freeToMove() and (r.Position-target.Position).Magnitude<3 end)
        end
        if not ok then log(label.." | etapa "..i.." nao confirmada. Confira a marcacao."); return false end
    end
    return true
end
local function relativePath(root,obj)
    local path={}
    while obj and obj~=root do
        table.insert(path,1,{name=obj.Name,class=obj.ClassName}); obj=obj.Parent
    end
    return obj==root and path or nil
end
local function exactPath(root,path)
    if not root or type(path)~="table" then return nil end
    for _,step in ipairs(path) do
        local found=nil
        for _,child in ipairs(root:GetChildren()) do
            if child.Name==step.name and child.ClassName==step.class then
                if found then return nil end
                found=child
            end
        end
        if not found then return nil end
        root=found
    end
    return root
end
local function npcSnapshot(key,r)
    if not Config.FarmNPC then return nil end
    local n=Auto.npc
    local root=Workspace:FindFirstChild(key)
    if not n or not n.target or not n.part or not n.part:IsA("BasePart") or not n.part:IsDescendantOf(n.target) or not n.target:IsDescendantOf(Workspace) or (n.part.Position-r.Position).Magnitude>12 then return nil end
    if not root or not n.target:IsDescendantOf(root) then root=Workspace end
    return {rootName=root~=Workspace and key or false,modelPath=relativePath(root,n.target),partPath=relativePath(n.target,n.part),position=n.part.Position,hit=n.localHit,target=n.target,part=n.part}
end
local function restoreNPC(my,c,r,snap)
    if not Config.FarmNPC then return true end
    if not snap then return false end
    local n=Auto.npc
    local target,part
    local ok=waitFor(my,c,8,function()
        local root=Workspace
        if snap.rootName then root=Workspace:FindFirstChild(snap.rootName) end
        if snap.target and snap.target:IsDescendantOf(Workspace) and snap.part and snap.part:IsDescendantOf(snap.target) then
            target,part=snap.target,snap.part
        else
            target=exactPath(root,snap.modelPath)
            part=target and exactPath(target,snap.partPath)
        end
        return target and target:IsA("Model") and not Players:GetPlayerFromCharacter(target) and part and part:IsA("BasePart") and (part.Position-snap.position).Magnitude<10 and (part.Position-r.Position).Magnitude<=12
    end)
    if not ok then return false end
    n.target=target; n.part=part; n.localHit=snap.hit
    if Auto.npcReset then Auto.npcReset() end
    return true
end
-- Door wizard. It moves during calibration; farm must be disabled until done.
DoorRoute.label=legenda(page,19,"Selecione portas reais; o assistente testa a passagem e grava a volta.",64)
legenda(page,18,"V67 | ASSISTENTE DE PORTAS",26)
function DoorRoute.message(txt)
    DoorRoute.label.Text=txt; log(txt)
end
function DoorRoute.alive(d)
    return ScreenGui.Parent~=nil and Heal.doorDraft==d and player.Character==d.character and not Config.FarmAtivo and not Heal.busy
end
function DoorRoute.clearPick(d)
    if d and d.connection then d.connection:Disconnect(); d.connection=nil end
end
function DoorRoute.stop(d,msg)
    DoorRoute.clearPick(d)
    if Heal.doorDraft~=d then return end
    Heal.doorDraft=nil; local _,h,r=getChar(); if h and r then h:MoveTo(r.Position) end
    frame.Visible=true; DoorRoute.message(msg)
end
function DoorRoute.fail(d,msg)
    DoorRoute.clearPick(d); d.running=false; frame.Visible=true
    DoorRoute.message(msg.." | Selecione novamente ou cancele.")
end
function DoorRoute.tryAuto(d)
    local _,_,r=getChar(); if not r or not DoorRoute.alive(d) then return end
    local a=DoorRoute.candidates(r); local chosen=nil
    if d.stage=="reverse1" or d.stage=="reverse2" then
        if a[1] and a[1].d<18 and (not a[2] or a[2].d-a[1].d>5) then chosen=a[1].object end
    elseif d.stage=="exit" then
        local rev=d.back[1] and unpackCF(d.back[1].door)
        local possible={}
        for _,x in ipairs(a) do
            if x.d>10 and rev and (x.pos-rev.Position).Magnitude>12 then possible[#possible+1]=x end
        end
        if #possible==1 then chosen=possible[1].object end
    end
    if chosen then task.defer(function() if DoorRoute.alive(d) and not d.running then DoorRoute.handle(d,chosen) end end)
    else
        frame.Visible=true
        DoorRoute.message(({reverse1="Selecione a porta de VOLTA para o NPC, dentro do tunel.",exit="Selecione a outra porta do tunel (saida para a cidade).",reverse2="Selecione a porta de VOLTA para o tunel, na cidade.",center="Selecione a porta de entrada do Centro Pokemon."})[d.stage] or "Selecione a porta atual.")
    end
end
function DoorRoute.handle(d,obj)
    if not DoorRoute.alive(d) or d.running then return end
    local c,h,r=getChar(); if c~=d.character then return end
    d.running=true; frame.Visible=false
    local stage=d.stage
    local ok,err=pcall(function()
        local step=DoorRoute.step(obj,r,stage=="exit" or stage=="reverse1")
        if not step then DoorRoute.fail(d,"Porta invalida"); return end
        if stage=="entry" or stage=="exit" then
            if not DoorRoute.cross(function() return DoorRoute.alive(d) end,h,r,step,true) then
                if DoorRoute.alive(d) then DoorRoute.fail(d,"Travessia nao confirmada; reinicie se mudou de mapa") end
                return
            end
            table.insert(d.out,step); d.stage=stage=="entry" and "reverse1" or "reverse2"
        elseif stage=="reverse1" or stage=="reverse2" then
            local forward=d.out[#d.out]
            if step.fromKey~=forward.toKey then DoorRoute.fail(d,"Mapa de retorno incorreto"); return end
            step.toKey=forward.fromKey; step.to=forward.from
            table.insert(d.back,1,step)
            d.stage=stage=="reverse1" and "exit" or "center"
        elseif stage=="center" then
            local centerKey=chunk()
            if not centerKey or centerKey~=step.fromKey then DoorRoute.fail(d,"Centro precisa estar em mapa externo carregado"); return end
            local rt={origin=d.origin,originPoint=d.originPoint,centerKey=centerKey,center=step.from,out=d.out,back=d.back}
            if not routeReady(rt,d.origin) then DoorRoute.fail(d,"Rota inconsistente"); return end
            d.stage="returning"; DoorRoute.message("Testando volta ao NPC antes de salvar.")
            for _,rev in ipairs(rt.back) do
                if not DoorRoute.cross(function() return DoorRoute.alive(d) end,h,r,rev,false) then
                    DoorRoute.stop(d,"Retorno nao confirmado. Rota anterior preservada; volte ao NPC para novo teste."); return
                end
            end
            if not DoorRoute.alive(d) or chunk()~=d.origin then DoorRoute.stop(d,"Retorno ao mapa original nao confirmado"); return end
            local cf=unpackCF(d.originPoint)
            h:MoveTo(r.Position); r.CFrame=cf; task.wait(.7)
            if not DoorRoute.alive(d) or (r.Position-cf.Position).Magnitude>10 then DoorRoute.stop(d,"Posicao original nao confirmada"); return end
            local p=Save.healProfiles[d.origin]; if type(p)~="table" then p={} end
            p.route=rt; Save.healProfiles[d.origin]=p
            Config.HealRoute=true; Save.solicitar()
            for _,refresh in ipairs(Save.visual.refresh) do pcall(refresh,false) end
            -- Restore the selected NPC if its original model was unloaded during calibration.
            local restored=not Config.FarmNPC
            if d.npc and Auto.npc then
                local snap=d.npc; local untilTime=os.clock()+6
                while DoorRoute.alive(d) and os.clock()<untilTime do
                    local root=snap.rootName and Workspace:FindFirstChild(snap.rootName) or Workspace
                    local target=exactPath(root,snap.modelPath)
                    local part=target and exactPath(target,snap.partPath)
                    if target and target:IsA("Model") and not Players:GetPlayerFromCharacter(target) and part and part:IsA("BasePart") and (part.Position-snap.position).Magnitude<10 and (part.Position-r.Position).Magnitude<=12 then
                        Auto.npc.target=target; Auto.npc.part=part; Auto.npc.localHit=snap.hit; Auto.npcReset(); restored=true; break
                    end
                    task.wait(.2)
                end
            end
            DoorRoute.stop(d,restored and "Rota salva e ativada. Clique Curar agora para testar o ciclo completo." or "Rota salva e ativada. Marque o NPC novamente e clique Curar agora.")
            return
        else DoorRoute.fail(d,"Etapa invalida"); return end
        d.running=false
        if DoorRoute.alive(d) then DoorRoute.tryAuto(d) end
    end)
    if not ok and DoorRoute.alive(d) then DoorRoute.fail(d,"Erro: "..tostring(err):sub(1,100)) end
end
btn(22,"1. Iniciar assistente no local do NPC",function()
    if Heal.busy or Config.FarmAtivo or calibrandoChave or Heal.routeDraft or Heal.doorDraft then DoorRoute.message("Desligue Farm Geral e encerre outras rotas."); return end
    local c,_,r=getChar(); local k=chunk()
    if not c or not k or centerLoaded() or not freeToMove() then DoorRoute.message("Comece no exterior, ao lado do treinador."); return end
    Heal.doorDraft={character=c,origin=k,originPoint=pack(r.CFrame),stage="entry",out={},back={},npc=npcSnapshot(k,r)}
    DoorRoute.message("Clique Selecionar porta e depois na entrada do tunel.")
end)
btn(23,"2. Selecionar porta atual (clique no mapa)",function()
    local d=Heal.doorDraft; if not d or d.running or not DoorRoute.alive(d) then return end
    DoorRoute.clearPick(d); frame.Visible=false
    task.delay(.25,function()
        if not DoorRoute.alive(d) or d.running then return end
        local mouse=player:GetMouse()
        d.connection=mouse.Button1Down:Connect(function()
            if not DoorRoute.alive(d) then DoorRoute.clearPick(d); return end
            if frame.Visible then return end
            local obj=DoorRoute.resolve(mouse.Target)
            if not obj then return end
            DoorRoute.clearPick(d)
            task.defer(function() DoorRoute.handle(d,obj) end)
        end)
    end)
end)
btn(24,"Cancelar assistente de portas",function()
    local d=Heal.doorDraft; if d then DoorRoute.stop(d,"Assistente cancelado. Rota anterior preservada.") end
end)
ScreenGui.Destroying:Connect(function() DoorRoute.clearPick(Heal.doorDraft); Heal.doorDraft=nil end)
local function enterCenter(my,c,h,r)
    if not outside(r) or not freeToMove() then log("Exterior ou menu nao confirmado."); return false end
    local door=unpackCF(current.p.door); local dir=door and flat(door.LookVector)
    if not dir then log("Porta invalida."); return false end
    local pos=door.Position
    log("Chegando ao ponto externo marcado.")
    h:MoveTo(r.Position)
    r.CFrame=CFrame.lookAt(pos,pos+dir)
    task.wait(.65)
    if not valid(my,c) then return false end
    if not centerLoaded() and (r.Position-pos).Magnitude>12 then log("Posicao rejeitada; sem repeticao automatica."); return false end
    local start=os.clock(); local step=0; local targets={4.5,10,16}; local nextTime=0
    local stable=0
    while valid(my,c) and os.clock()-start<16 do
        if centerLoaded() and (r.Position-pos).Magnitude>40 then
            stable=stable+1
            if stable>=3 then entry=r.Position; log("Entrada confirmada pelo jogo."); return true end
        else stable=0 end
        if not centerLoaded() and freeToMove() and step<#targets and os.clock()>=nextTime then
            if step==0 or (r.Position-(pos+dir*targets[step])).Magnitude<6 then
                step=step+1; h:MoveTo(pos+dir*targets[step]); nextTime=os.clock()+2
            end
        end
        task.wait(.2)
    end
    log("Entrada nao confirmada. Confira o ponto e a direcao da porta."); return false
end
local function interiorRoute(r)
    -- Standard interior: preserve the tested route, translated from the arrival point.
    local origin=Vector3.new(599.63,405.14,782.62)
    if not entry or not centerLoaded() then return false end
    local shift=entry-origin
    if shift.Magnitude<4 then
        NEAR=Vector3.new(599.63,405.18,795.96)
        COUNTER=Vector3.new(599.63,405.27,800.35)
        EXIT=Vector3.new(599.58,405.24,779.70)
        EXITNEXT=EXIT+Vector3.new(0,0,-3)
        return true
    end
    -- If the shared template is rotated, prefer a visible nurse model as heading.
    local dir=Vector3.new(0,0,1)
    local model=Workspace:FindFirstChild("PokeCenter")
    local best=math.huge
    if model then for _,o in ipairs(model:GetDescendants()) do
        if o:IsA("Model") and o.Name:lower():find("nurse",1,true) then
            local part=o:FindFirstChild("HumanoidRootPart") or o:FindFirstChild("Head")
            if part and part:IsA("BasePart") then
                local d=(part.Position-entry).Magnitude
                local heading=flat(part.Position-entry)
                if heading and d<best and d>10 and d<45 then best=d; dir=heading end
            end
        end
    end end
    NEAR=entry+dir*13.34+Vector3.new(0,.04,0)
    COUNTER=entry+dir*17.73+Vector3.new(0,.13,0)
    EXIT=entry-dir*2.92+Vector3.new(0,.10,0)
    EXITNEXT=EXIT-dir*3
    return true
end
local glyphs={
    ["rbxassetid://1753552436:685:0:145:101"]="W",
    ["rbxassetid://1753552436:429:105:80:101"]="k",
    ["rbxassetid://1753551721:106:564:95:105"]="O",
    ["rbxassetid://1753551721:206:431:49:129"]="j",
    ["rbxassetid://1753551721:514:431:119:105"]="%",
    ["rbxassetid://1753551721:637:431:86:105"]="0",
    ["rbxassetid://1753552436:0:0:80:101"]="L",
    ["rbxassetid://1753552436:0:525:131:101"]="w",
    ["rbxassetid://1753552436:135:525:83:101"]="x",
    ["rbxassetid://1753552436:201:0:89:101"]="N",
    ["rbxassetid://1753552436:221:420:121:101"]="m",
    ["rbxassetid://1753552436:222:525:73:101"]="z",
    ["rbxassetid://1753552436:266:105:77:101"]="b",
    ["rbxassetid://1753552436:294:0:90:101"]="P",
    ["rbxassetid://1753552436:346:420:78:101"]="n",
    ["rbxassetid://1753552436:347:105:78:101"]="h",
    ["rbxassetid://1753552436:388:0:92:101"]="R",
    ["rbxassetid://1753552436:428:420:57:101"]="r",
    ["rbxassetid://1753552436:484:0:87:101"]="T",
    ["rbxassetid://1753552436:775:630:27:101"]=".",
    ["rbxassetid://1753552436:84:0:113:101"]="M",
    ["rbxassetid://1753552436:874:420:87:101"]="v",
    ["rbxassetid://1753618137:0:264:90:103"]="G",
    ["rbxassetid://1753618137:0:501:76:103"]="e",
    ["rbxassetid://1753618137:0:899:79:101"]="2",
    ["rbxassetid://1753618137:83:899:91:101"]="4",
    ["rbxassetid://1753618137:155:264:89:103"]="S",
    ["rbxassetid://1753618137:344:264:79:103"]="d",
    ["rbxassetid://1753618137:371:899:90:101"]="B",
    ["rbxassetid://1753618137:427:264:40:103"]="l",
    ["rbxassetid://1753618137:448:0:37:103"]="i",
    ["rbxassetid://1753618137:465:899:90:101"]="D",
    ["rbxassetid://1753618137:559:899:81:101"]="E",
    ["rbxassetid://1753618137:566:371:59:103"]="t",
    ["rbxassetid://1753618137:644:899:81:101"]="F",
    ["rbxassetid://1753618137:714:635:70:103"]="c",
    ["rbxassetid://1753618137:720:371:78:126"]="p",
    ["rbxassetid://1753618137:725:501:78:127"]="g",
    ["rbxassetid://1753618137:729:899:89:101"]="H",
    ["rbxassetid://1753618137:781:134:82:103"]="5",
    ["rbxassetid://1753618137:788:635:79:103"]="s",
    ["rbxassetid://1753618137:807:501:87:127"]="y",
    ["rbxassetid://1753618137:80:501:80:103"]="o",
    ["rbxassetid://1753618137:836:766:68:101"]="/",
    ["rbxassetid://1753618137:867:134:82:103"]="C",
    ["rbxassetid://1753618137:871:635:78:103"]="u",
    ["rbxassetid://1753618137:884:371:77:103"]="a",
    ["rbxassetid://1753618137:908:766:50:101"]="1",
    ["rbxassetid://1753618137:94:264:57:103"]="J",
}
local function front() return pg:FindFirstChild("FrontGui") end
local function chat()
    local f=front(); local o=f and f:FindFirstChild("ChatBox")
    return visible(o) and o or nil
end
local function boxRect(o)
    if not o or not o:IsA("GuiObject") or not visible(o) then return nil end
    local p,s=o.AbsolutePosition,o.AbsoluteSize
    if s.X<=0 or s.Y<=0 then return nil end
    local sg=o:FindFirstAncestorOfClass("ScreenGui")
    if sg and not sg.IgnoreGuiInset then p=p+GuiService:GetGuiInset() end
    local vp=Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize
    local x,y=p.X+s.X/2,p.Y+s.Y/2
    if not vp or x<0 or y<0 or x>=vp.X or y>=vp.Y then return nil end
    return x,y
end
local function normalize(s)
    -- string.gsub retorna texto e quantidade de substituicoes.
    -- Guardar em uma variavel garante apenas um retorno.
    local normalized = tostring(s):lower():gsub("<[^>]+>",""):gsub("[^%w?]","")
    return normalized
end
local function glyph(o)
    local r,z=o.ImageRectOffset,o.ImageRectSize
    return glyphs[o.Image..":"..r.X..":"..r.Y..":"..z.X..":"..z.Y] or "?"
end
local function words(root)
    local out={}
    if not root then return out end
    for _,o in ipairs(root:GetDescendants()) do
        if visible(o) and o:IsA("GuiObject") then
            if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.TextTransparency<.99 and o.Text~="" then
                table.insert(out,{o=o,text=o.Text})
            end
            local a={}
            for _,g in ipairs(o:GetChildren()) do
                if (g:IsA("ImageLabel") or g:IsA("ImageButton")) and tonumber(g.Name) and visible(g) and g.ImageTransparency<.99 then table.insert(a,g) end
            end
            if #a>0 then
                table.sort(a,function(a,b) return tonumber(a.Name)<tonumber(b.Name) end)
                local t={}; for _,g in ipairs(a) do table.insert(t,glyph(g)) end
                table.insert(out,{o=o,text=table.concat(t)})
            end
            if o:IsA("GuiButton") and (normalize(o.Name)=="yes" or normalize(o.Name)=="no") then table.insert(out,{o=o,text=o.Name}) end
        end
    end
    return out
end
local function capture(tag)
    local d={tag=tag,t=os.clock(),objects={}}
    for _,n in ipairs({"FrontGui","MainGui","BackGui"}) do
        local root=pg:FindFirstChild(n)
        if root then
            for _,o in ipairs(root:GetDescendants()) do
                if #d.objects>=2500 then break end
                if o:IsA("GuiObject") and visible(o) then
                    local p,z=o.AbsolutePosition,o.AbsoluteSize
                    local row={path=o:GetFullName(),class=o.ClassName,pos={p.X,p.Y},size={z.X,z.Y},active=o.Active}
                    if o:IsA("TextLabel") or o:IsA("TextButton") then row.text=o.Text end
                    if o:IsA("ImageLabel") or o:IsA("ImageButton") then
                        row.image=o.Image; row.offset={o.ImageRectOffset.X,o.ImageRectOffset.Y}; row.rect={o.ImageRectSize.X,o.ImageRectSize.Y}
                    end
                    table.insert(d.objects,row)
                end
            end
        end
    end
    table.insert(snapshots,d); if #snapshots>12 then table.remove(snapshots,1) end
end
local function click(my,c,x,y)
    if not valid(my,c) or not x or not y then return false end
    local ok=pcall(function()
        VIM:SendMouseMoveEvent(x,y,game)
        VIM:SendMouseButtonEvent(x,y,0,true,game,1)
        task.wait(.05)
        VIM:SendMouseButtonEvent(x,y,0,false,game,1)
    end)
    return ok
end
local function clickObj(my,c,o)
    local x,y=boxRect(o)
    return click(my,c,x,y)
end
local function key(my,c,k)
    if not valid(my,c) then return end
    pcall(function() VIM:SendKeyEvent(true,k,false,game); task.wait(.05); VIM:SendKeyEvent(false,k,false,game) end)
end
local function go(my,c,h,r,point,timeout)
    if not valid(my,c) or not inside(r) or not freeToMove() then return false end
    h:MoveTo(point)
    local ok=waitFor(my,c,timeout,function() return (r.Position-point).Magnitude<2 or not freeToMove() or not inside(r) end)
    if valid(my,c) and inside(r) and freeToMove() then h:MoveTo(r.Position) end
    return ok and (r.Position-point).Magnitude<3
end
local function prompt()
    local f=front()
    local p=f and f:FindFirstChild("YesOrNoPrompt")
    if visible(p) and boxRect(p) then return p end
end
local function choices()
    local p=prompt()
    if not p then return nil,nil,nil end
    local yes=p:FindFirstChild("YesButton",true)
    if not (yes and yes:IsA("GuiButton") and visible(yes) and boxRect(yes)) then yes=nil end
    return yes,p
end
local function interactionIndicator()
    local main=pg:FindFirstChild("MainGui")
    local p=main and main:FindFirstChild("ImageLabel")
    if p and p:IsA("ImageLabel") and p.Image:match("6607841823$") and visible(p) and boxRect(p) then return p end
end
-- The observed cursor indicator is authoritative; the world ray can hit a wall.
local function nurseHover(my,c,r,opened)
    local center=Workspace:FindFirstChild("PokeCenter")
    local cam=Workspace.CurrentCamera
    if not center or not cam or not valid(my,c) then return false end
    local nurse=center:FindFirstChild("Nurse",true)
    if not nurse or not nurse:IsA("Model") then return false end
    local part=nurse:FindFirstChild("Head") or nurse:FindFirstChild("HumanoidRootPart") or nurse:FindFirstChild("Torso")
    if not part or not part:IsA("BasePart") or (part.Position-r.Position).Magnitude>8.5 then
        log("Enfermeira fora de alcance."); return false
    end
    local inset=GuiService:GetGuiInset()
    local vp=cam.ViewportSize
    -- Try both coordinate conventions, plus small offsets around the NPC.
    -- No click is sent until the game's actual interaction indicator is visible.
    local offsets={Vector2.new(0,0),inset,-inset,Vector2.new(0,vp.Y*.03),Vector2.new(0,-vp.Y*.03),Vector2.new(vp.X*.015,0),Vector2.new(-vp.X*.015,0)}
    for _,offset in ipairs(offsets) do
        if not valid(my,c) or opened() then return false end
        local p,on=cam:WorldToViewportPoint(part.Position)
        local x,y=math.floor(p.X+offset.X+.5),math.floor(p.Y+offset.Y+.5)
        if on and p.Z>0 and x>=0 and y>=0 and x<vp.X and y<vp.Y then
            local ok=pcall(function() VIM:SendMouseMoveEvent(x,y,game) end)
            if ok then
                task.wait(.35)
                if not valid(my,c) or opened() then return false end
                local loc=UserInputService:GetMouseLocation()
                local near=math.abs(loc.X-p.X)<vp.X*.07 and (math.abs(loc.Y-p.Y)<vp.Y*.07 or math.abs(loc.Y-inset.Y-p.Y)<vp.Y*.07)
                if near and interactionIndicator() then
                    log(string.format("Indicador confirmado | mouse %.0f,%.0f",loc.X,loc.Y))
                    return true,x,y
                end
            end
        end
    end
    return false
end
local function dialogueText(box)
    local a={}
    for _,w in ipairs(words(box)) do
        local normalized = normalize(w.text)
        table.insert(a,normalized)
    end
    return table.concat(a," ")
end
local function heal(my,c,h,r)
    if not inside(r) then log("Centro nao confirmado."); return false end
    local function opened() return chat()~=nil or prompt()~=nil end
    if not opened() then
        if not waitFor(my,c,10,freeToMove) then log("Aguardando menu do centro falhou."); capture("entrada_bloqueada"); return false end
        log("Andando ate o balcao.")
        if not go(my,c,h,r,NEAR,8) and not opened() then
            log("Nao chegou perto do balcao."); capture("balcao"); return false
        end
        if not opened() then
            -- Do not stop two studs early: the interaction range may be smaller.
            h:MoveTo(COUNTER)
            waitFor(my,c,7,function()
                return opened() or (r.Position-COUNTER).Magnitude<.65 or not inside(r)
            end)
            if not valid(my,c) or not inside(r) then return false end
            if freeToMove() then h:MoveTo(r.Position) end
            if not opened() and (r.Position-COUNTER).Magnitude>3 then
                log("Nao chegou ao balcao."); capture("balcao"); return false
            end
        end
    end
    frame.Visible=false
    log("Procurando indicador de interacao no balcao.")
    for attempt=1,3 do
        if not valid(my,c) then return false end
        if opened() then break end
        local hovered,x,y=nurseHover(my,c,r,opened)
        if not valid(my,c) then return false end
        if opened() then break end
        capture("interacao_hover_"..attempt)
        if hovered and interactionIndicator() then
            -- Preserve the confirmed pointer location: the icon follows the mouse.
            local ok=pcall(function()
                VIM:SendMouseButtonEvent(x,y,0,true,game,1)
                task.wait(.08)
                VIM:SendMouseButtonEvent(x,y,0,false,game,1)
            end)
            log(ok and "Clique no ponto de interacao; aguardando dialogo." or "Falha ao enviar clique.")
            if waitFor(my,c,3,opened) then break end
        end
        if not valid(my,c) then return false end
    end
    if not valid(my,c) then return false end
    if not opened() then
        frame.Visible=true
        log("Clique na enfermeira; continuarei ao abrir a conversa (30s).")
        capture("sem_dialogo")
        if not waitFor(my,c,30,opened) then log("Conversa nao iniciada. Exporte o JSON."); return false end
        frame.Visible=false
    end
    capture("inicio_dialogo")
    local accepted=false
    local sentYes=false
    local attempts=0
    local lastInput=-math.huge
    local stableMenu=nil
    local start=os.clock()
    local lastText=""
    local lastChange=os.clock()
    local lastAdvance=-math.huge
    while valid(my,c) and inside(r) and os.clock()-start<100 do
        local now=os.clock()
        local box=chat()
        local yes,p=choices()
        local txt=dialogueText(box)
        if txt~=lastText then
            lastText=txt; lastChange=now
        end
        -- A sent click alone does not prove confirmation: wait for the prompt to disappear.
        if sentYes and not p and not accepted then
            accepted=true
            lastChange=now
            capture("yes_fechou")
            log("Yes desapareceu apos clique; aguardando fim do dialogo.")
        end
        if p then
            stableMenu=nil
            if yes and not accepted and now-lastInput>1.8 then
                if attempts>=3 then frame.Visible=true; log("Yes sem resposta. Exporte o JSON."); capture("yes_sem_resposta"); return false end
                attempts=attempts+1
                capture("yes_tentativa_"..attempts)
                if clickObj(my,c,yes) then sentYes=true; log("YesButton: tentativa "..attempts) end
                lastInput=now
            elseif not yes and now-lastInput>3 then
                frame.Visible=true; log("Confirmacao sem YesButton reconhecido. Exporte."); capture("prompt_sem_yes"); return false
            end
        elseif box then
            stableMenu=nil
            -- Never advance a page while letters are still changing.
            if now-lastChange>=.65 and now-lastAdvance>=1.3 and now-lastInput>=1.2 then
                capture("avanco_dialogo")
                local f=front()
                local arrow=f and f:FindFirstChild("ChatArrowPointer")
                if visible(arrow) and boxRect(arrow) then clickObj(my,c,arrow)
                else clickObj(my,c,box) end
                lastInput=now; lastAdvance=now
            end
        elseif accepted and freeToMove() then
            stableMenu=stableMenu or now
            if now-stableMenu>=4 then
                healedDialog=true; frame.Visible=true
                capture("dialogo_finalizado")
                log("Confirmacao e dialogo concluidos. HP/PP ainda nao verificados.")
                return true
            end
        else stableMenu=nil end
        task.wait(.15)
    end
    if valid(my,c) then
        frame.Visible=true; log("Cura nao confirmada; nao sairei automaticamente. Exporte."); capture("timeout_cura")
    end
    return false
end
local function leave(my,c,h,r)
    if not waitFor(my,c,8,freeToMove) or not inside(r) then log("Nao e possivel sair neste estado."); return false end
    log("Caminhando ate a saida.")
    if not go(my,c,h,r,NEAR,8) then log("Falha no caminho de saida."); return false end
    h:MoveTo(EXIT)
    if not waitFor(my,c,8,function() return outside(r) or not freeToMove() or (r.Position-EXIT).Magnitude<1.2 end) then log("Nao chegou a saida."); return false end
    if valid(my,c) and inside(r) and freeToMove() then h:MoveTo(EXITNEXT) end
    if not waitFor(my,c,14,function() return outside(r) and freeToMove() end) then log("Saida nao confirmada. Sem TP para fora."); capture("saida"); return false end
    log("Saida confirmada pelo jogo."); return true
end

local function returnFarm(my,c,h,r)
    if not outside(r) or not freeToMove() then log("Saida nao confirmada."); return false end
    local target=unpackCF(current.p.farm)
    if not target then log("Retorno invalido."); return false end
    h:MoveTo(r.Position); r.CFrame=target
    task.wait(.8)
    if not valid(my,c) then return false end
    if not outside(r) or (r.Position-target.Position).Magnitude>=10 then log("Retorno nao confirmado."); return false end
    return true
end
local function cycle(my)
    local c,h,r=getChar()
    if not c then return false end
    local rt=current.route
    if rt then
        if not routeFollow(my,c,h,r,rt.out,"Ida ao Centro") then return false end
        if chunk()~=rt.centerKey then log("Mapa do Centro nao confirmado."); return false end
        current.key=rt.centerKey; current.p={door=rt.center}
    end
    if not enterCenter(my,c,h,r) then return false end
    -- The menu can become visible before the arrival animation has settled.
    if not waitFor(my,c,10,freeToMove) then log("Menu do centro nao liberado."); capture("menu_entrada"); return false end
    local last=r.Position
    local stableSince=os.clock()
    if not waitFor(my,c,5,function()
        if (r.Position-last).Magnitude>.25 then last=r.Position; stableSince=os.clock() end
        return os.clock()-stableSince>=.8 and inside(r) and freeToMove()
    end) then log("Chegada interna instavel."); capture("entrada_instavel"); return false end
    entry=r.Position
    if not interiorRoute(r) then return false end
    if not heal(my,c,h,r) or not valid(my,c) then return false end
    if not leave(my,c,h,r) or not valid(my,c) then return false end
    if rt then
        if not routeFollow(my,c,h,r,rt.back,"Volta ao NPC") then return false end
        if chunk()~=rt.origin then log("Mapa original nao confirmado."); return false end
        current.key=rt.origin; current.p={farm=current.originPoint}
        if not returnFarm(my,c,h,r) then return false end
        if not restoreNPC(my,c,r,current.npc) then log("Retorno OK, treinador nao confirmado. Marque o NPC novamente."); return false end
        return true
    end
    return returnFarm(my,c,h,r)
end
-- Timer is measured only while the general farm switch is on. Expiry waits for a safe overworld state.
function Heal.clock(now,active,enabled)
    local delta=Heal.lastTick and math.max(0,now-Heal.lastTick) or 0
    Heal.lastTick=now
    local running=active and enabled and not Heal.hold and not Heal.busy
    if running and Heal.wasRunning then Heal.elapsed=Heal.elapsed+delta end
    Heal.wasRunning=running
    if not enabled then Heal.elapsed=0 end
    return Heal.elapsed>=Config.HealIntervalo*60
end
function Heal.need(v,now)
    if not Config.HealNeed then return nil end
    local snap=Auto.partySnapshot
    if snap and now-snap.time<=180 then
        local dead=0
        for _,c in pairs(snap.slots) do if c.state=="dead" then dead=dead+1 end end
        if dead>=Config.HealDead then return tostring(dead).." derrotados observados" end
    end
    if Config.HealPP and not Captura.modoRun() and v and v.menu and Auto.ppExhaustion(v)=="zero" then return "PP zero confirmado" end
    return nil
end
function Heal.tick()
    local p,key=profile()
    local now=os.clock(); local due=Heal.clock(now,Config.FarmAtivo,Config.AutoHeal)
    local remaining=math.max(0,math.ceil(Config.HealIntervalo*60-Heal.elapsed))
    if Config.HealRoute then
        local rt=p and p.route
        points.Text=(key or "Mapa indefinido").." | Rota manual: "..(routeReady(rt,key) and ("OK | ida "..#rt.out.." / volta "..#rt.back) or "nao configurada").."\nInterior: automatico"
    else
        points.Text=(key or "Mapa indefinido").." | Porta: "..(p and unpackCF(p.door) and "OK" or "--").." | Retorno: "..(p and unpackCF(p.farm) and "OK" or "--").."\nInterior: automatico"
    end
    timer.Text=Heal.hold and "Farm bloqueado | liberar manualmente" or (Heal.busy and "Cura em andamento" or (Config.AutoHeal and string.format("Proxima cura: %02d:%02d",math.floor(remaining/60),remaining%60) or "Cura por tempo desligada"))
    if Heal.hold or Heal.routeDraft or Heal.doorDraft then return true end
    local need=Config.HealNeed and Auto.healReason or nil
    if not Heal.manual and not (Config.FarmAtivo and ((Config.AutoHeal and due) or need)) then return false end
    if calibrandoChave then return false end
    if not ready(p,key) then
        if Heal.manual then Heal.manual=false end
        status.Text=Config.HealRoute and "Rota manual nao salva para este mapa." or "Sem pontos para este mapa. Marque porta e retorno."
        return false
    end
    local v=Auto.get(true)
    if centerLoaded() then Heal.manual=false; Heal.hold=true; log("Centro ja aberto. Saia manualmente antes de liberar."); return true end
    if v.active or v.party or v.bag or (emBatalhaConfirmada and now-ultimoSinalBatalha<3) or Auto.strategy.request or not freeToMove() then
        status.Text="Cura pendente | "..(need or "tempo").." | aguardando fim da batalha / menu."
        return false
    end
    local c,h,r=getChar(); if not c then return false end
    current={p=p,key=key}; entry=nil; healedDialog=false
    if Config.HealRoute then
        current.route=p.route; current.originPoint=pack(r.CFrame); current.npc=npcSnapshot(key,r)
        if Config.FarmNPC and not current.npc then
            Heal.manual=false; Heal.hold=true; log("Marque o treinador e fique perto dele antes da cura."); return true
        end
    end
    Heal.busy=true; Heal.wasFarm=Config.FarmAtivo; Heal.isManual=Heal.manual; Heal.isNeed=need~=nil; Heal.manual=false; Heal.token=Heal.token+1
    local my=Heal.token
    local wasVisible=frame.Visible
    ScreenGui:SetAttribute("HealBusy",true)
    frame.Visible=false
    h:MoveTo(r.Position)
    local ok,result=pcall(cycle,my)
    local finished=ok and result==true and valid(my,c)
    Heal.busy=false; Heal.lastTick=nil; Heal.elapsed=0
    ScreenGui:SetAttribute("HealBusy",false)
    if ScreenGui.Parent then
        frame.Visible=wasVisible or not finished
        if finished then
            Auto.sessionEmpty={}; Auto.observedParty={}; Auto.memoryMoves={}; Auto.partySnapshot=nil; Auto.healReason=nil; Auto.stats.heals=Auto.stats.heals+1; Auto.reset(); Auto.resetStrategy(); Auto.cache=nil; PP.pendente=nil
            emBatalhaConfirmada=false; ultimoSinalBatalha=0; ultimoAtaque=-math.huge; ultimoFight=-math.huge
            Auto.guard.inBattle=false; Auto.guard.values={}; Auto.guard.last=os.clock(); Auto.guard.attempts=0; Heal.hold=false; log("Ciclo concluido. Dialogo confirmado; HP/PP nao medidos. Farm retomado se ativo.")
        else
            Heal.hold=true
            local _,hh,rr=getChar(); if hh and rr and freeToMove() then hh:MoveTo(rr.Position) end
            if not ok then log("Erro: "..tostring(result):sub(1,120).." | farm pausado") else status.Text=status.Text.." | Farm pausado"; atualizarStatus("Cura falhou/cancelada | farm pausado") end
        end
    end
    return true
end
end

-- V44: mochila experimental. Somente controles rotulados e alvos verificados.
function Auto.itemLabel(t)
    if type(t)~="string" or t:find("?",1,true) then return nil end
    return (t:lower():gsub("[^%a%d]",""))
end
function Auto.itemFind(root,labels)
    if not Auto.visible(root) then return nil end
    local wanted={}; for _,label in ipairs(labels) do wanted[label]=true end
    local found=nil
    for _,o in ipairs(root:GetDescendants()) do
        if o:IsA("GuiButton") then
            local r=Auto.nativeButton(o)
            if r then
                local a=Auto.itemLabel(o.Name); local b=Auto.itemLabel(Auto.read(o)); local c=o:IsA("TextButton") and Auto.itemLabel(o.Text) or nil
                if wanted[a or ""] or wanted[b or ""] or wanted[c or ""] then
                    if found and found.o~=o then return nil end
                    found=r
                end
            end
        end
    end
    return found
end
function Auto.itemStatus(t)
    Auto.smartLabel.Text=t; atualizarStatus(t)
end
function Auto.exportItems()
    local data={version=47,objects={}}
    local main=PlayerGui:FindFirstChild("MainGui")
    for _,name in ipairs({"BagBackdrop","PartyBackdrop","BattleGui"}) do
        local root=main and main:FindFirstChild(name)
        if root and Auto.visible(root) then
            for _,o in ipairs(root:GetDescendants()) do
                if o:IsA("GuiObject") and Auto.visible(o) and #data.objects<1200 then
                    local r=Auto.rect(o)
                    local row={path=o:GetFullName(),class=o.ClassName,x=r.x,y=r.y,w=r.w,h=r.h,active=o.Active}
                    if o:IsA("TextLabel") or o:IsA("TextButton") then row.text=o.Text end
                    if o:IsA("ImageLabel") or o:IsA("ImageButton") then row.image=o.Image; row.offset={o.ImageRectOffset.X,o.ImageRectOffset.Y}; row.rect={o.ImageRectSize.X,o.ImageRectSize.Y} end
                    data.objects[#data.objects+1]=row
                end
            end
        end
    end
    if type(writefile)=="function" then
        local file="Rebirth_Mochila_V49_"..os.time()..".json"
        local ok=pcall(function() writefile(file,Save.http:JSONEncode(data)) end)
        Auto.itemStatus(ok and ("Exportado: "..file) or "Falha na exportacao")
    else Auto.itemStatus("Sem acesso a arquivos") end
end
function Auto.itemFail(t)
    Auto.item=nil; Auto.itemHold={reason=t,tries=0,next=0}; Auto.strategy.itemAttempt=true
    Auto.itemStatus("Itens | "..t.." | voltando a batalha")
    return true
end
function Auto.itemTarget(v,p)
    if not v.party or not Auto.visible(v.partyRoot) then return nil end
    local found=nil
    for i=1,6 do
        local slot=v.partyRoot:FindFirstChild("Slot"..i)
        local card=slot and slot:FindFirstChild("Slot")
        local name=card and Auto.nameKey(Auto.read(card:FindFirstChild("NameContainer")))
        local state=card and Auto.hpFromGui(card,Auto.read(card:FindFirstChild("HealthContainer")))
        if name==p.target and state==(p.kind=="revive" and "dead" or "alive") then
            local r=Auto.nativeButton(card)
            if found or not r then return nil end
            found=r
        end
    end
    return found
end
function Auto.itemDecision(v,st)
    if st.itemAttempt or v.hpState~="alive" or not v.ownName then return nil end
    local key=Auto.nameKey(v.ownName)
    if not key then return nil end
    if Config.SmartPotion and v.hpRatio and v.hpRatio<=Config.PotionThreshold/100 then
        return {kind="potion",target=key,before=v.hpNow,labels={"potion"}}
    end
    if Config.SmartRevive and v.hpRatio and v.hpRatio>=.65 then
        local best=nil
        for k,c in pairs(Auto.observedParty) do
            if c.state=="dead" and k~=key and os.clock()-c.time<180 and (not best or k<best) then best=k end
        end
        if best then return {kind="revive",target=best,labels={"revive"}} end
    end
end
function Auto.itemRecover(v)
    local p=Auto.itemHold
    if not p then return false end
    if not v.bag and not v.party then
        Auto.itemHold=nil; Auto.cache=nil
        Auto.itemStatus("Itens indisponiveis | batalha retomada")
        return false
    end
    local root=v.party and v.partyRoot or v.bagRoot
    local close=root and (Auto.nativeButton(root:FindFirstChild("CancelButton")) or Auto.itemFind(root,{"cancel","cancelbutton","close","closebutton","back","backbutton","exit","exitbutton","return","returnbutton"}))
    -- Mandatory replacement has no Cancel; hand control back to the team handler.
    if v.party and not close and v.hpState=="dead" then Auto.itemHold=nil; return false end
    if not Config.FarmAtivo then return true end
    if close and os.clock()>=(p.next or 0) and (p.tries or 0)<8 then
        p.tries=(p.tries or 0)+1; p.next=os.clock()+.9
        Auto.partyClick(close); Auto.cache=nil
        Auto.itemStatus("Itens | fechando menu para continuar")
    else
        Auto.itemStatus("Itens | aguardando fechar menu; se necessario feche manualmente")
    end
    return true
end
function Auto.itemTick(v)
    if Auto.itemHold then return Auto.itemRecover(v) end
    local st=Auto.strategy
    local p=Auto.item
    if p then
        if not Config.AutoBatalha or not (p.kind=="potion" and Config.SmartPotion or p.kind=="revive" and Config.SmartRevive) then return Auto.itemFail("cancelado") end
        if os.clock()>p.deadline then return Auto.itemFail("sem confirmacao da interface") end
        if os.clock()<(p.next or 0) then return true end
        if p.kind=="potion" and (p.phase=="target" or p.phase=="verify") and v.hpNow and Auto.nameKey(v.ownName)==p.target and v.hpNow>p.before and not v.bag and not v.party then
            Auto.stats.potions=Auto.stats.potions+1; Auto.item=nil; Auto.itemStatus("Potion | aumento de HP observado"); return true
        end
        if p.phase=="open" then
            if v.bag then p.phase="select"; p.next=os.clock()+.3
            elseif v.menu and v.cancel and not p.cancelSent then p.cancelSent=Auto.click(v.cancel); p.next=os.clock()+.6
            elseif v.bagButton and not p.bagSent then p.bagSent=Auto.click(v.bagButton,"item"); p.next=os.clock()+.6 end
        elseif p.phase=="select" and v.bag then
            local r=Auto.itemFind(v.bagRoot,p.labels)
            if r and Auto.click(r) then p.phase="use"; p.next=os.clock()+.6 end
        elseif p.phase=="use" then
            -- Sem alvo escolhido, nao confirmar itens em interface desconhecida.
            if v.party then p.phase="target"
            elseif v.bag then
                local use=Auto.itemFind(v.bagRoot,{"use","usebutton"})
                if use and Auto.click(use) then p.phase="target"; p.next=os.clock()+.6 end
            end
        elseif p.phase=="target" and v.party then
            local r=Auto.itemTarget(v,p)
            if r and Auto.partyClick(r) then p.phase="verify"; p.next=os.clock()+1
            else return Auto.itemFail("alvo indisponivel") end
        elseif p.phase=="verify" and p.kind=="revive" and v.party then
            for i=1,6 do
                local slot=v.partyRoot:FindFirstChild("Slot"..i); local card=slot and slot:FindFirstChild("Slot")
                if card and Auto.nameKey(Auto.read(card:FindFirstChild("NameContainer")))==p.target and Auto.hpFromGui(card,Auto.read(card:FindFirstChild("HealthContainer")))=="alive" then
                    Auto.observedParty[p.target]={state="alive",time=os.clock()}; Auto.stats.revives=Auto.stats.revives+1
                    Auto.partySnapshot=nil; Auto.healReason=nil; p.phase="close"; break
                end
            end
        elseif p.phase=="close" then
            if not v.party and not v.bag then Auto.item=nil; Auto.itemStatus("Revive | alvo vivo observado"); return true end
            local root=v.party and v.partyRoot or v.bagRoot
            local close=Auto.itemFind(root,{"cancel","cancelbutton","close","closebutton","back","backbutton"})
            if close and Auto.click(close) then p.next=os.clock()+1 end
        end
        Auto.itemStatus("Itens | "..p.kind.." | "..p.phase.." | "..p.target)
        return true
    end
    if v.party or v.bag or not (v.menu or v.fight) or Auto.pending or st.request or st.verify then return false end
    if not Config.AutoBatalha then return false end
    if Config.AutoCaptura and capturaLiberada() and Captura.alvo() then return false end
    p=Auto.itemDecision(v,st)
    if not p then return false end
    st.itemAttempt=true; p.phase="open"; p.deadline=os.clock()+18; Auto.item=p
    Auto.itemStatus("Itens | iniciando "..p.kind)
    return true
end
-- V49: progresso real, sem considerar alternancia de menus como progresso.
function Auto.progress(v)
    local out={}
    if v.ownName and not v.ownName:find("?",1,true) then out.own=v.ownName end
    if v.foeName and not v.foeName:find("?",1,true) then out.foe=v.foeName end
    if v.ownHP and not v.ownHP:find("?",1,true) then out.hp=v.ownHP end
    if v.foeHP and not v.foeHP:find("?",1,true) then out.foeHP=v.foeHP end
    for i,r in pairs(v.cards or {}) do if r.pp~=nil then out["pp"..i]=tostring(r.pp) end end
    local function hpBar(panel)
        local div=panel and panel:FindFirstChild("hpdiv")
        local box=div and (div:FindFirstChild("container") or div:FindFirstChild("RoundedFrame"))
        local fill=box and box:FindFirstChild("fill")
        if box and fill and Auto.visible(box) and Auto.inGame(fill) and math.abs(box.AbsoluteSize.X)>0 then
            return tostring(math.floor(math.abs(fill.AbsoluteSize.X)/math.abs(box.AbsoluteSize.X)*100+.5))
        end
    end
    out.ownBar=hpBar(v.own); out.foeBar=hpBar(v.foe)
    return out
end
function Auto.progressChanged(previous,now)
    local changed=false
    -- PP slots belong to the current Pokemon, not to the previous one.
    if now.own and previous.own and now.own~=previous.own then
        for i=1,4 do previous["pp"..i]=nil end
        previous.hp=nil; previous.ownBar=nil
    end
    if now.foe and previous.foe and now.foe~=previous.foe then previous.foeHP=nil; previous.foeBar=nil end
    for k,value in pairs(now) do
        if previous[k]~=nil and previous[k]~=value then changed=true end
        previous[k]=value
    end
    return changed
end
function Auto.guardObserve(v,now)
    local g=Auto.guard
    local active=v.active or v.party or v.bag
    if not active then
        if g.inBattle and now-(g.lastActive or now)>=3 then
            if g.counted then Auto.stats.ended=Auto.stats.ended+1 end
            g.inBattle=false; g.counted=false; g.values={}; g.attempts=0; g.last=now; g.menu=nil; g.menuSince=nil
        end
        return false
    end
    g.lastActive=now
    if not g.inBattle then
        g.inBattle=true; g.values={}; g.attempts=0; g.last=now; g.next=0
        g.counted=false
    end
    if v.active and not g.counted then Auto.stats.encounters=Auto.stats.encounters+1; g.counted=true end
    if Auto.progressChanged(g.values,Auto.progress(v)) then g.last=now; g.attempts=0; g.next=0; g.holdCount=0 end
    if v.bag or v.party then
        local m=v.bag and "bag" or "party"
        if g.menu~=m then g.menu=m; g.menuSince=now end
    else g.menu=nil; g.menuSince=nil end
    return true
end
Auto.history={}
function Auto.note(kind,detail)
    local a=Auto.history
    a[#a+1]={time=os.clock(),kind=kind,detail=tostring(detail or ""):sub(1,350)}
    if #a>120 then table.remove(a,1) end
end
function Auto.retryDelay(n)
    return math.min(120,15*2^math.min(3,math.max(0,(n or 1)-1)))
end
function Auto.guardPause(reason)
    local g=Auto.guard
    if not g.hold then Auto.stats.pauses=Auto.stats.pauses+1 end
    if not g.hold then
        g.holdCount=(g.holdCount or 0)+1
        g.retryAt=os.clock()+Auto.retryDelay(g.holdCount)
        Auto.note("pausa",reason)
    end
    g.hold=reason
    atualizarStatus("Monitor | pausado: "..reason)
    if Auto.guardLabel then Auto.guardLabel.Text="Monitor pausado | "..reason end
end
function Auto.releaseGuard()
    Auto.guard={attempts=0,last=os.clock()}; Auto.item=nil; Auto.itemHold=nil; Auto.mapWalk={}
    Auto.reset(); Auto.resetStrategy(); Auto.cache=nil
    Auto.note("liberacao","manual")
    atualizarStatus("Monitor liberado; nova leitura")
end
function Auto.hasPrompt()
    local front=PlayerGui:FindFirstChild("FrontGui")
    if front then
        for _,o in ipairs(front:GetChildren()) do
            if (o.Name=="YesOrNoPrompt" or o.Name=="ChatBox") and Auto.visible(o) then return true end
        end
    end
    return false
end
function Auto.canRetry(v,modal,canMove)
    if modal then return false end
    if v.active or v.party or v.bag then
        return v.menu or v.fight~=nil or v.struggle~=nil or v.party or v.bag or (v.hpState=="dead" and v.monster~=nil)
    end
    return canMove==true
end
function Auto.resumeGuard(now,v)
    local g=Auto.guard
    if not g.hold then return true end
    if now<(g.retryAt or 0) then return false end
    local c=LocalPlayer.Character
    local h=c and c:FindFirstChildOfClass("Humanoid")
    local r=c and c:FindFirstChild("HumanoidRootPart")
    local movable=h and r and h.Health>0 and h.WalkSpeed>1 and not h.PlatformStand and not r.Anchored
    if not Auto.canRetry(v,Auto.hasPrompt(),movable==true) then
        g.retryAt=now+10; return false
    end
    Auto.note("retomada",g.hold)
    g.hold=nil; g.retryAt=nil; g.attempts=0; g.last=now; g.next=0; g.errors=0; g.menuSince=now
    Auto.reset(); Auto.cache=nil; Auto.mapWalk={}
    local st=Auto.strategy
    if st.request and st.request.attempt then st.attempted[st.request.attempt]=true end
    st.request=nil; st.verify=nil; st.selected=nil; st.selectionWait=nil; st.returnTeam=nil; st.nextTry=now+1
    -- If a bag is still open, use the existing item recovery flow, not a new item attempt.
    Auto.item=nil; Auto.itemHold=v.bag and {reason="retomada do monitor",tries=0,next=0} or nil
    if v.bag then st.itemAttempt=true end
    if not (v.active or v.party or v.bag) then
        Auto.resetStrategy(); emBatalhaConfirmada=false; ultimoSinalBatalha=0; g.inBattle=false; g.values={}
    end
    Auto.stats.recoveries=Auto.stats.recoveries+1
    atualizarStatus("Monitor | retomando apos nova leitura")
    return true
end
function Auto.guardClose(v)
    local root=v.party and v.partyRoot or v.bagRoot
    if not root then return false end
    local close=Auto.nativeButton(root:FindFirstChild("CancelButton")) or Auto.itemFind(root,{"cancel","cancelbutton","close","closebutton","back","backbutton","exit","exitbutton","return","returnbutton"})
    if close then return Auto.partyClick(close) end
    return false
end
function Auto.guardDecision(v,g,now)
    if not (Config.Watchdog and Config.AutoBatalha) then return nil end
    -- No modo captura exclusiva, o monitor nao deve abrir Fight.
    if Captura.modoRun() then return nil end
    if not (v.active or v.party or v.bag) then return nil end
    local st=Auto.strategy
    if v.party and not Config.AutoTroca and not Auto.item and not Auto.itemHold then return nil end
    local orphan=v.bag and not Auto.item and not Auto.itemHold and now-(Captura.ultimo or -math.huge)>8
    local exhausted=Auto.itemHold and (Auto.itemHold.tries or 0)>=8
    local stuck=now-g.last>=(Config.GuardTimeout or 45)
    if not orphan and not stuck and not exhausted then return nil end
    if now<(g.next or 0) then return nil end
    if g.attempts>=3 then return "pause" end
    if v.bag or (v.party and v.hpState~="dead") then return "close" end
    if v.menu and v.cancel and v.hpState~="dead" then return "cancel" end
    if v.fight and v.hpState~="dead" then return "fight" end
    return "pause"
end
function Auto.guardTick(v,now)
    local g=Auto.guard
    Auto.guardObserve(v,now)
    if Auto.hasPrompt() then return false end
    local action=Auto.guardDecision(v,g,now)
    if not action then return false end
    if action=="pause" then Auto.guardPause("sem progresso confirmado; confira a tela"); return true end
    g.attempts=g.attempts+1; g.next=now+5
    Auto.stats.recoveries=Auto.stats.recoveries+1
    local st=Auto.strategy
    if st.request and st.request.attempt then st.attempted[st.request.attempt]=true end
    if st.verify and st.verify.attempt then st.attempted[st.verify.attempt]=true end
    st.request=nil; st.verify=nil; st.returnTeam=nil; st.selected=nil; st.selectionWait=nil
    st.itemAttempt=true; st.nextTry=now+5
    Auto.item=nil; Auto.itemHold=nil; Auto.reset()
    local ok=action=="close" and Auto.guardClose(v) or action=="cancel" and Auto.partyClick(v.cancel) or action=="fight" and Auto.partyClick(v.fight)
    Auto.cache=nil
    atualizarStatus("Monitor | "..action.." | "..g.attempts.."/3 | "..(ok and "enviado" or "controle nao identificado"))
    return true
end
function Auto.exportGuard()
    local v=Auto.get(true)
    local data={version=57,history=Auto.history,status=statusAtual,stats=Auto.stats,guard=Auto.guard,loop=Auto.loop,healHold=Heal.hold,healBusy=Heal.busy,farm=Config.FarmAtivo,mapRetries=Auto.mapWalk.retries,view={own=v.ownName,foe=v.foeName,hp=v.ownHP,foeHP=v.foeHP,menu=v.menu,party=v.party,bag=v.bag,progress=Auto.progress(v)},healReason=Auto.healReason}
    local ok=type(writefile)=="function" and pcall(function() writefile("Rebirth_Monitor_V57_"..os.time()..".json",Save.http:JSONEncode(data)) end)
    atualizarStatus(ok and "Diagnostico exportado" or "Falha ao exportar")
end
function Auto.updateStats(now,active)
    local g=Auto.guard
    local delta=g.statsAt and math.max(0,math.min(5,now-g.statsAt)) or 0
    g.statsAt=now
    if active and g.wasActive then Auto.stats.seconds=Auto.stats.seconds+delta end
    g.wasActive=active
    if g.renderAt and now-g.renderAt<1 then return end
    g.renderAt=now
    local a=Auto.stats
    Auto.statsLabel.Text=string.format("Tempo ativo: %02d:%02d:%02d\nEncontros detectados: %d | encerrados: %d\nReducoes de PP observadas: %d | trocas: %d\nCiclos de cura: %d | Potion: %d | Revive: %d\nRecuperacoes do monitor: %d | pausas: %d\nXP/vitorias: nao confirmados pela interface",math.floor(a.seconds/3600),math.floor(a.seconds/60)%60,math.floor(a.seconds)%60,a.encounters,a.ended,a.ppUsed,trocasConfirmadas,a.heals,a.potions,a.revives,a.recoveries,a.pauses)
    Auto.guardLabel.Text=g.hold and ("Monitor pausado | "..g.hold) or ("Monitor | "..(Config.Watchdog and "ativo" or "desligado").." | cura: "..(Auto.healReason or "sem pedido"))
end
-- V49 visual studio: in-place themes, no external assets or HTTP.
do
    local V=Save.visual
    local palettes={
        Natal={"101c19","20352d","253f34","345245","496657","d94d55","53b687","f0f8ef","b4cbbb"},
        Halloween={"180f21","291b35","352444","493054","674775","f18a39","aa76e3","fff3e7","d1b8d8"},
        Cyberpunk={"10111e","1c1830","252440","353157","4d4776","b35cff","40d6dc","f6edff","bfb8df"},
        Oceano={"0c1b29","132b3d","1b3a4e","285168","41667c","27b7dc","72d9c8","ecfaff","a7c5d6"},
        Sakura={"241923","342535","463044","593c51","78566c","df77aa","bc9cde","fff3fa","d8b7ce"},
        Esmeralda={"101d1a","1b312a","244137","325448","4b6b5d","30c796","9abf62","edfdf6","b0ccbf"},
        Vulcao={"211716","332222","47302e","5b3a36","79514a","f47747","e6aa52","fff3ea","d7b5a9"},
    }
    local keys={"BgPrincipal","BgHeader","BgCard","BgCardHover","BordaSutil","AcentoPrim","AcentoSec","TextoClaro","TextoSec"}
    local function color(hex) return Color3.fromRGB(tonumber(hex:sub(1,2),16),tonumber(hex:sub(3,4),16),tonumber(hex:sub(5,6),16)) end
    local page=Pages.Visual
    local choices={}
    local current=legenda(page,1,"Tema atual",30)
    current.Font=Enum.Font.GothamBold; current.TextSize=16
    legenda(page,0,"ESTUDIO VISUAL / personalizacao do painel",26)
    local function button(text,order,fn)
        local b=Instance.new("TextButton",page)
        b.LayoutOrder=order; b.Size=UDim2.new(1,0,0,36); b.Text=text; b.Font=Enum.Font.GothamSemibold; b.TextSize=12
        b.BackgroundColor3=Tema.BgCard; b.TextColor3=Tema.TextoClaro; b.BorderSizePixel=0
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,9)
        b.Activated:Connect(fn); return b
    end
    local function fit()
        local cam=Workspace.CurrentCamera; if not cam then return end
        local vp=cam.ViewportSize; MainScale.Scale=V.scale(vp.X,vp.Y,Config.UISize)
        local p=MainFrame.AbsolutePosition
        local size=MainFrame.AbsoluteSize
        MainFrame.Position=UDim2.fromOffset(math.clamp(p.X,4,math.max(4,vp.X-size.X-4)),math.clamp(p.Y,4,math.max(4,vp.Y-size.Y-4)))
    end
    V.fit=fit
    local function apply()
        local name=V.effective(Config.UITheme,Config.SeasonalAuto,os.date("*t").month)
        local old=table.clone(Tema); local new=table.clone(V.base)
        for i,hex in ipairs(palettes[name] or {}) do new[keys[i]]=color(hex) end
        local function map(c)
            for _,key in ipairs(keys) do if c==old[key] then return new[key] end end
            return c
        end
        for _,o in ipairs(ScreenGui:GetDescendants()) do
            if o:IsA("GuiObject") and o.Name~="CalibrationSwatch" and o~=MiraFrame then
                o.BackgroundColor3=map(o.BackgroundColor3)
                if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then o.TextColor3=map(o.TextColor3) end
                if o:IsA("ScrollingFrame") then o.ScrollBarImageColor3=map(o.ScrollBarImageColor3) end
            elseif o:IsA("UIStroke") and o.Parent~=MiraFrame then o.Color=map(o.Color)
            elseif o:IsA("UIGradient") then
                local points={}; for _,k in ipairs(o.Color.Keypoints) do points[#points+1]=ColorSequenceKeypoint.new(k.Time,map(k.Value)) end
                o.Color=ColorSequence.new(points)
            end
        end
        for k,v in pairs(new) do Tema[k]=v end
        -- These controls change state independently of their background color.
        for _,render in ipairs(V.refresh) do render(false) end
        for k,b in pairs(TabButtons) do b.BackgroundColor3=k==Save.aba and Tema.AcentoPrim or Tema.BgCard; b.TextColor3=k==Save.aba and Color3.new(1,1,1) or Tema.TextoSec end
        for k,b in pairs(choices) do b.Text=(k==name and "[ATIVO]  " or "")..k; b.BackgroundColor3=k==name and Tema.BgCardHover or Tema.BgCard end
        current.Text="Tema atual: "..name
        current.TextColor3=Tema.AcentoPrim
        SubTitleLabel.Text="V67  /  "..name.."  •  TAB"
        Save.solicitar()
    end
    V.apply=apply
    for i,name in ipairs(V.names) do
        local selected=name
        choices[name]=button(name,i+1,function() Config.UITheme=selected; Config.SeasonalAuto=false; apply(); V.autoButton.Text="Temas sazonais automaticos: OFF" end)
    end
    V.autoButton=button("Temas sazonais automaticos: "..(Config.SeasonalAuto and "ON" or "OFF"),11,function()
        Config.SeasonalAuto=not Config.SeasonalAuto; V.autoButton.Text="Temas sazonais automaticos: "..(Config.SeasonalAuto and "ON" or "OFF"); apply()
    end)
    legenda(page,12,"Modo sazonal: Halloween em outubro, Natal em dezembro. Nos outros meses usa o tema escolhido.",56)
    local function number(order,description,value,min,max,callback)
        legenda(page,order,description,32)
        local b=Instance.new("TextBox",page); b.LayoutOrder=order+1; b.Size=UDim2.new(1,0,0,36); b.Text=tostring(value); b.ClearTextOnFocus=false
        b.Font=Enum.Font.GothamSemibold; b.TextSize=13; b.TextColor3=Tema.TextoClaro; b.BackgroundColor3=Tema.BgCard; b.BorderSizePixel=0
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,9)
        b.FocusLost:Connect(function() local v=tonumber(b.Text); if not v or v~=v then v=value end; v=math.floor(math.clamp(v,min,max)); value=v; b.Text=tostring(v); callback(v); Save.solicitar() end)
    end
    number(13,"Escala do painel (%) | 70 a 115",Config.UISize,70,115,function(n) Config.UISize=n; fit() end)
    number(15,"Monitor: segundos sem progresso | 25 a 120",Config.GuardTimeout,25,120,function(n) Config.GuardTimeout=n end)
    button("Centralizar painel",17,function() fit(); local vp=Workspace.CurrentCamera.ViewportSize; local sz=MainFrame.AbsoluteSize; MainFrame.Position=UDim2.fromOffset(math.max(4,(vp.X-sz.X)/2),math.max(4,(vp.Y-sz.Y)/2)) end)
    button("Salvar configuracoes",18,function() Save.gravar() end)
    legenda(page,19,"TAB mostra ou esconde. O tema nao altera os dados do farm, calibracoes ou equipe.",52)
    local lastViewport=nil; local lastMonth=os.date("*t").month
    task.spawn(function()
        while ScreenGui.Parent do
            local cam=Workspace.CurrentCamera; local vp=cam and cam.ViewportSize
            if vp and vp~=lastViewport then lastViewport=vp; if MainFrame.Visible then fit() end end
            local month=os.date("*t").month
            if month~=lastMonth then lastMonth=month; if Config.SeasonalAuto then apply() end end
            task.wait(1)
        end
    end)
    apply()
end

-- V49: leitura da tela de aprendizado e escolha conservadora.
Auto.learnUI={lastClick=0,state=nil,lastSeen=0,attempts=0}
function Auto.learnLines(root)
    local groups,lines={},{}
    if not root then return lines end
    for _,o in ipairs(root:GetDescendants()) do
        if Auto.visible(o) then
            if o:IsA("ImageLabel") and tonumber(o.Name) and o.ImageTransparency<.99 then
                local a=groups[o.Parent] or {}; groups[o.Parent]=a; a[#a+1]=o
            end
        end
    end
    for _,a in pairs(groups) do
        table.sort(a,function(x,y) return tonumber(x.Name)<tonumber(y.Name) end)
        local t,ok={},true
        for i,o in ipairs(a) do
            if tonumber(o.Name)~=i then ok=false; break end
            t[i]=Auto.glyphs[Auto.signature(o) or ""] or "?"
        end
        if ok then lines[#lines+1]={text=table.concat(t),x=a[1].AbsolutePosition.X,y=a[1].AbsolutePosition.Y} end
    end
    table.sort(lines,function(a,b) if a.y~=b.y then return a.y<b.y end return a.x<b.x end)
    return lines
end
function Auto.learnText(root)
    local t={}; for _,r in ipairs(Auto.learnLines(root)) do t[#t+1]=r.text end
    return table.concat(t):lower():gsub("%s","")
end
function Auto.learnWordMatch(raw,expected)
    if #raw~=#expected then return false end
    local known=0
    for i=1,#raw do
        local c=raw:sub(i,i)
        if c~="?" then if c~=expected:sub(i,i) then return false end; known=known+1 end
    end
    return known>=math.ceil(#expected*.7)
end
function Auto.learnPrefix(text,prefix)
    return Auto.learnWordMatch(text:sub(1,#prefix),prefix)
end
function Auto.learnPrompt(text)
    text=tostring(text or ""):lower():gsub("%s","")
    local function key(v) return v and Auto.nameKey(v) or nil end
    local offer="shouldamovebedeletedandreplacedwith"
    local giveup="giveuponlearningthemove"
    -- A pergunta de desistir e segura mesmo sem ler o nome ou o ponto de interrogacao.
    -- learnScreen so aceita esta fase com YesOrNoPrompt visivel.
    if #text>#giveup and Auto.learnPrefix(text,giveup) then
        local suffix=text:sub(#giveup+1):gsub("%?$", "")
        return "giveup",key(suffix)
    end
    if text:sub(-1)~="?" then return nil end
    if #text>#offer+1 and Auto.learnPrefix(text,offer) then return "offer",key(text:sub(#offer+1,-2)) end
    local old,new=text:match("^forget([%a%?%-]+)andlearn([%a%?%-]+)%?$")
    if old and new then return "replace",key(old),key(new) end
    old,new=text:match("^should([%a%?%-]+)beforgottenandreplacedwith([%a%?%-]+)%?$")
    if old and new then return "replace",key(old),key(new) end
    old=text:match("^forgetthemove([%a%?%-]+)%?$") or text:match("^forget([%a%?%-]+)%?$")
    if old then return "replace",key(old) end
    -- A ultima linha pode ser visivel antes da primeira. Nunca autorizar troca por esse fragmento.
    new=text:match("^andreplacedwith([%a%?%-]+)%?$")
    if new then return "replace",nil,key(new) end
    return nil
end
function Auto.learnIntro(text,active)
    -- Restrict advancing to actual learn-move dialogue, never other battle prompts.
    local name=text:match("^[%a%-]+istryingtolearnthemove([%a%-]+)[%.!]$") or text:match("^[%a%-]+istryingtolearn([%a%-]+)[%.!]$") or text:match("^[%a%-]+wantstolearnthemove([%a%-]+)[%.!]$") or text:match("^[%a%-]+wantstolearn([%a%-]+)[%.!]$")
    if name then return "intro",Auto.nameKey(name) end
    if text:match("^but[%a%-]+alreadyknowsfourmoves[%.!]$") or text:match("^but[%a%-]+can.tlearnmorethanfourmoves[%.!]$") or text:match("^but[%a%-]+cannotlearnmorethanfourmoves[%.!]$") or text:match("^[%a%-]+alreadyknowsfourmoves[%.!]$") then return "intro" end
    if active and (text:match("^[%a%-]+didnotlearnthemove[%a%-]+[%.!]$") or text:match("^[%a%-]+didnotlearn[%a%-]+[%.!]$") or text:match("^[%a%-]+learned[%a%-]+[%.!]$") or text:match("^[%a%-]+forgothowtouse[%a%-]+[%.!]$")) then return "result" end
    return nil
end
function Auto.learnCard(o)
    local p,z=o.AbsolutePosition,o.AbsoluteSize
    local r={button=Auto.nativeButton(o),description=""}
    if not r.button or z.X<=0 or z.Y<=0 then return nil end
    for _,line in ipairs(Auto.learnLines(o)) do
        local y=(line.y-p.Y)/z.Y
        local t=line.text
        if y<.20 then
            if line.x<p.X+z.X*.58 then r.name=t else r.kind=Auto.typeName(t) end
        elseif y<.48 then
            local n=t:match("^Power:(%d+)$"); if n then r.power=tonumber(n) elseif t=="Power:--" then r.power=0 end
            n=t:match("^Acc:(%d+)$"); if n then r.acc=tonumber(n) elseif t=="Acc:--" then r.acc=100 end
            n=t:match("^PP:(%d+)$"); if n then r.pp=tonumber(n) end
        else r.description=r.description..t end
    end
    -- Some long type names start closer to center; use first row's rightmost text.
    local top={}; for _,line in ipairs(Auto.learnLines(o)) do if (line.y-p.Y)/z.Y<.20 then top[#top+1]=line end end
    table.sort(top,function(a,b) return a.x<b.x end)
    if #top==2 then r.name=top[1].text; r.kind=Auto.typeName(top[2].text) end
    r.key=Auto.nameKey(r.name)
    local icon=o:FindFirstChild("ImageLabel")
    local categories={["rbxassetid://13045601677"]="physical",["rbxassetid://13045609417"]="special",["rbxassetid://13045612232"]="status"}
    r.category=icon and icon:IsA("ImageLabel") and categories[icon.Image] or nil
    if not r.key or not r.kind or r.power==nil or r.acc==nil or not r.pp or r.pp<1 or not r.category or r.acc<1 or r.acc>100 or r.power>250 then return nil end
    return r
end
Auto.learnProtected={surf=true,fly=true,cut=true,strength=true,rocksmash=true,waterfall=true,dive=true,flash=true,rockclimb=true,defog=true,falseswipe=true}
Auto.learnVariable={acrobatics=true,endeavor=true,flail=true,reversal=true,["return"]=true,frustration=true,lowkick=true,grassknot=true,gyroball=true,electroball=true,facade=true,hex=true,weatherball=true,storedpower=true,punishment=true,eruption=true,waterspout=true,heavyslam=true,heatcrash=true,beatup=true,bulletseed=true,rockblast=true,iciclespear=true,tailslap=true}
function Auto.learnValue(r,mode)
    local k=r.key
    local score=r.power*r.acc/100*(Auto.penaltyMoves[k] or 1)
    score=score+(mode=="farm" and math.min(r.pp,40)*.7 or math.min(r.pp,40)*.25)
    if Auto.priorityMoves[k] then score=score+12 end
    if Auto.recoveryMoves[k] then score=score+10 end
    if k=="flamecharge" then score=score+12 end
    if r.category=="status" then return 0 end
    return score
end
function Auto.learnSetScore(cards,mode)
    local total=0
    for _,r in ipairs(cards) do total=total+Auto.learnValue(r,mode)*.35 end
    for t in pairs(Auto.typeChart) do
        local best=0
        for _,r in ipairs(cards) do
            if r.category~="status" then best=math.max(best,Auto.learnValue(r,mode)*(Auto.multiplier(r.kind,{t}) or 0)) end
        end
        total=total+best/18
    end
    return total
end
function Auto.learnDecision(cards,mode)
    if #cards~=5 then return nil,"Leitura incompleta" end
    local new=cards[5]
    if new.category=="status" then
        if new.key=="agility" and mode=="farm" then
            for i=1,4 do if cards[i].key=="flamecharge" then return 5,"Agility redundante para farm" end end
        end
        return 5,"Golpe de status sem melhoria de farm confirmada"
    end
    if new.power<=0 or Auto.learnVariable[new.key] or Auto.learnProtected[new.key] or not Auto.movePower[new.key] then return nil,"Golpe novo especial ou desconhecido" end
    local old={cards[1],cards[2],cards[3],cards[4]}
    local base=Auto.learnSetScore(old,mode)
    local best,delta=nil,0
    for i,r in ipairs(old) do
        -- Preserve utility, conditional attacks, unknown moves, and physical/special mix.
        if r.category~="status" and r.category==new.category and r.power>0 and not Auto.learnProtected[r.key] and not Auto.learnVariable[r.key] and Auto.movePower[r.key] then
            local sameType=false
            for j,c in ipairs(old) do if j~=i and c.kind==r.kind and c.category~="status" then sameType=true end end
            if (r.kind==new.kind or sameType) and Auto.learnValue(new,mode)>Auto.learnValue(r,mode)+8 then
                local candidate={old[1],old[2],old[3],old[4]}; candidate[i]=new
                local gain=Auto.learnSetScore(candidate,mode)-base
                if gain>delta then best,delta=i,gain end
            end
        end
    end
    if best and delta>=5 then return best,"Melhoria de dano/PP e cobertura" end
    -- Only automatically refuse a clearly redundant weaker damaging move.
    for _,r in ipairs(old) do
        if r.kind==new.kind and r.category==new.category and Auto.movePower[r.key] and not Auto.learnVariable[r.key] and Auto.learnValue(r,mode)>=Auto.learnValue(new,mode)+12 and r.pp>=new.pp and r.acc>=new.acc and not Auto.priorityMoves[new.key] and not Auto.recoveryMoves[new.key] then
            return 5,"Golpe mais fraco e redundante"
        end
    end
    return 5,"Sem melhoria segura; preservar golpes"
end
-- V54: reconhecer a frase de recusa independentemente da quebra de linha,
-- de instancias duplicadas e da pontuacao. Nunca confirmar Yes generico.
function Auto.learnRefusalText(text)
    local t=tostring(text or ""):lower():gsub("%s", "")
    local phrase="giveuponlearningthemove"
    for i=1,#t-#phrase+1 do
        local sample=t:sub(i,i+#phrase-1)
        if Auto.learnWordMatch(sample,phrase) then return true end
    end
    return false
end
function Auto.learnRefusalScreen()
    local front=PlayerGui:FindFirstChild("FrontGui")
    if not front then return nil end
    local prompt
    for _,o in ipairs(front:GetDescendants()) do
        if o.Name=="YesOrNoPrompt" and Auto.visible(o) and Auto.nativeButton(o:FindFirstChild("YesButton")) then prompt=o; break end
    end
    if not prompt then return nil end
    for _,layer in ipairs(PlayerGui:GetChildren()) do
        if layer.Name=="FullScreenFrontGui" or layer.Name=="FrontGui" then
            for _,msg in ipairs(layer:GetDescendants()) do
                if (msg.Name=="BattleMsg" or msg.Name=="ChatBox") and Auto.visible(msg) then
                    local text=Auto.learnText(msg)
                    if Auto.learnRefusalText(text) then return {phase="giveup",prompt=prompt,text=text} end
                    local groups={}
                    for _,o in ipairs(msg:GetDescendants()) do
                        if Auto.visible(o) then
                            if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.TextTransparency<1 and Auto.learnRefusalText(o.Text) then
                                return {phase="giveup",prompt=prompt,text=o.Text}
                            elseif o:IsA("ImageLabel") and tonumber(o.Name) and o.ImageTransparency<.99 then
                                local a=groups[o.Parent] or {}; groups[o.Parent]=a; a[#a+1]=o
                            end
                        end
                    end
                    local lines={}
                    for _,a in pairs(groups) do
                        table.sort(a,function(x,y) return tonumber(x.Name)<tonumber(y.Name) end)
                        local chars={}
                        for _,o in ipairs(a) do chars[#chars+1]=Auto.glyphs[Auto.signature(o) or ""] or "?" end
                        lines[#lines+1]={text=table.concat(chars),x=a[1].AbsolutePosition.X,y=a[1].AbsolutePosition.Y}
                    end
                    table.sort(lines,function(a,b) if a.y~=b.y then return a.y<b.y end return a.x<b.x end)
                    local parts={}
                    for _,line in ipairs(lines) do parts[#parts+1]=line.text end
                    local raw=table.concat(parts)
                    if Auto.learnRefusalText(raw) then return {phase="giveup",prompt=prompt,text=raw} end
                end
            end
        end
    end
    return nil
end
function Auto.learnScreen()
    local front=PlayerGui:FindFirstChild("FrontGui")
    local fs=PlayerGui:FindFirstChild("FullScreenFrontGui")
    local msg=fs and fs:FindFirstChild("BattleMsg")
    local prompt=front and front:FindFirstChild("YesOrNoPrompt")
    local text=msg and Auto.visible(msg) and Auto.learnText(msg) or ""
    local phase,name,newName=Auto.learnPrompt(text)
    local promptVisible=prompt and Auto.visible(prompt)
    if promptVisible and not phase and msg and Auto.visible(msg) then
        local lines=Auto.learnLines(msg)
        for i,line in ipairs(lines) do
            local candidate=line.text:lower():gsub("%s", "")
            -- Require the actual refusal sentence, not a generic Yes/No prompt.
            local refusal="giveuponlearningthemove"
            if Auto.learnPrefix(candidate,refusal) then
                local tail=candidate:sub(#refusal+1)
                if tail=="" and lines[i+1] then tail=lines[i+1].text end
                phase,name="giveup",Auto.nameKey(tail:gsub("%?$", ""))
                break
            end
        end
    end
    if promptVisible and phase then return {phase=phase,name=name,newName=newName,prompt=prompt,text=text} end
    if front then
        for _,frame in ipairs(front:GetChildren()) do
            if frame.Name=="Frame" and Auto.visible(frame) then
                local cards,header={},false
                for _,o in ipairs(frame:GetChildren()) do
                    if o.Name=="RoundedFrame" and o:IsA("GuiButton") and Auto.visible(o) then cards[#cards+1]=o
                    elseif o:IsA("Frame") and Auto.learnWordMatch(Auto.learnText(o),"whichmoveshouldbeforgotten?") then header=true end
                end
                if header then
                    if #cards~=5 then return {phase="incomplete",text="cartoes: "..#cards} end
                    table.sort(cards,function(a,b)
                        local ap,bp=a.AbsolutePosition,b.AbsolutePosition
                        if math.abs(ap.Y-bp.Y)>5 then return ap.Y<bp.Y end
                        return ap.X<bp.X
                    end)
                    local rows={}; for i,o in ipairs(cards) do
                        rows[i]=Auto.learnCard(o)
                        if not rows[i] then
                            -- O quinto cartao (novo golpe) ocupa sozinho a terceira linha.
                            local p=cards[5].AbsolutePosition; local a,b=cards[3].AbsolutePosition,cards[4].AbsolutePosition
                            local refuse=p.Y>math.max(a.Y,b.Y)+5 and p.X>math.min(a.X,b.X) and p.X<math.max(a.X,b.X) and Auto.nativeButton(cards[5]) or nil
                            return {phase="incomplete",text="cartao "..i..": "..Auto.learnText(o),refuse=refuse}
                        end
                    end
                    return {phase="cards",cards=rows}
                end
            end
        end
    end
    local refusal=Auto.learnRefusalScreen()
    if refusal then return refusal end
    if promptVisible and Auto.learnUI.state then return {phase="unknown",text=text,prompt=prompt} end
    if not promptVisible and msg and Auto.visible(msg) then
        local stage,move=Auto.learnIntro(text,Auto.learnUI.state)
        if stage then return {phase=stage,name=move,text=text,msg=msg} end
    end
    return nil
end
function Auto.learnNo(prompt)
    if not prompt then return nil end
    local yes=prompt:FindFirstChild("YesButton")
    local no=prompt:FindFirstChild("NoButton") or prompt:FindFirstChild("ImageButton")
    if not yes or not no or no==yes or no.AbsolutePosition.Y<=yes.AbsolutePosition.Y then return nil end
    return Auto.nativeButton(no)
end
function Auto.learnTick(now)
    local q=Auto.learnUI
    local v=Auto.learnScreen()
    if not v then
        if q.state and now-q.lastSeen<3 then return true end
        q.state=nil; q.lastPhase=nil; q.lastAction=nil; q.choice=nil; q.name=nil; q.old=nil; q.attempts=0; q.lastSignature=nil; q.reject=nil; q.lastClick=0; q.retryAt=nil
        return false
    end
    q.lastSeen=now
    local c=LocalPlayer.Character; local h=c and c:FindFirstChildOfClass("Humanoid"); local r=c and c:FindFirstChild("HumanoidRootPart")
    if h and r then h:MoveTo(r.Position) end
    Auto.guard.last=now; Auto.guard.attempts=0; Auto.guard.menuSince=now
    emBatalhaConfirmada=true; ultimoSinalBatalha=now
    local function status(t) if Auto.learnLabel then Auto.learnLabel.Text=t end; atualizarStatus(t) end
    -- Refusal is keyed by the prompt itself; changing glyphs must not reset its delay.
    local signature=v.phase.."|"..(v.phase=="giveup" and tostring(v.prompt) or (v.text or ""))
    if v.cards then for _,card in ipairs(v.cards) do signature=signature.."|"..card.key..":"..card.power..":"..card.pp end end
    if q.lastSignature~=signature then
        q.lastSignature=signature; q.lastPhase=v.phase; q.lastAction=nil; q.attempts=0; q.phaseSince=now; q.retryAt=nil
    end
    if not Config.AutoLearnMoves or not Config.AutoBatalha or not Config.FarmAtivo or calibrandoChave then status("Aprendizado automatico desativado"); return true end
    if now-q.phaseSince<.6 or now-q.lastClick<1.2 then return true end
    if (q.attempts or 0)>=3 then
        if not q.retryAt then q.retryAt=now+8 end
        if now<q.retryAt then status("Aprendizado | aguardando nova tentativa"); return true end
        q.attempts=0; q.retryAt=nil
    end
    local target=nil
    if v.phase=="intro" or v.phase=="result" then
        q.state=true; if v.name then q.name=v.name end
        if Auto.visible(v.msg) then target=Auto.rect(v.msg) end
        status("Aprendizado | avancando mensagem")
    elseif v.phase=="offer" then
        q.state=true; q.name=v.name; q.choice=nil; q.old=nil; q.reject=nil
        target=Auto.nativeButton(v.prompt:FindFirstChild("YesButton"))
        status("Aprendizado | analisando "..(v.name or "golpe novo"))
    elseif v.phase=="cards" then
        q.state=true
        local new=v.cards[5]
        local i,why=Auto.learnDecision(v.cards,Config.LearnFarm and "farm" or "balanced")
        if q.reject or (q.name and new.key~=q.name) or not i or (i<5 and not Config.LearnReplace) then
            i=5; why="Preservar golpes atuais: "..tostring(why)
        end
        q.name=new.key; q.choice=i; q.old=i<5 and v.cards[i].key or nil; q.reject=i==5
        target=v.cards[i].button
        status((i==5 and "Recusar "..new.name or "Trocar "..v.cards[i].name.." por "..new.name).." | "..why)
    elseif v.phase=="incomplete" then
        q.state=true; q.choice=5; q.old=nil; q.reject=true
        target=v.refuse; status("Aprendizado | leitura parcial; recusa segura")
    elseif v.phase=="giveup" then
        -- O Yes desta pergunta preserva os quatro golpes, inclusive apos reiniciar script.
        q.state=true; q.choice=5; q.reject=true
        target=Auto.nativeButton(v.prompt:FindFirstChild("YesButton")); status("Confirmar recusa automatica de "..(v.name or "golpe novo"))
    elseif v.phase=="replace" then
        local safe=Config.LearnReplace and q.state and q.choice and q.choice<5 and q.old and q.old==v.name and v.newName and v.newName==q.name
        if safe then target=Auto.nativeButton(v.prompt:FindFirstChild("YesButton")); status("Confirmar troca de "..q.old.." por "..q.name)
        else q.state=true; q.reject=true; q.choice=5; q.old=nil; target=Auto.learnNo(v.prompt); status("Aprendizado | cancelar substituicao nao confirmada") end
    elseif v.phase=="unknown" then
        -- Nao apertar Yes em pergunta ilegivel. Se for uma troca, cancelar quando o texto estabilizar.
        status("Aprendizado | aguardando leitura da pergunta")
        return true
    end
    if target and Auto.partyClick(target) then
        q.lastClick=now; q.lastAction=true; q.attempts=(q.attempts or 0)+1; Auto.cache=nil; Auto.reset()
    elseif not target then status("Aprendizado | aguardando controle reconhecido")
    else status("Aprendizado | clique bloqueado; nova tentativa") end
    return true
end

-- V50: anti-inatividade independente do motor de batalha.
do
    local row = criarToggle("Anti-AFK (inatividade)", "AntiAFK", 8, false, Pages.Farm)
    local label = legenda(Pages.Farm,9,"Anti-AFK | inicializando",44)
    local okService, virtualUser = pcall(function() return game:GetService("VirtualUser") end)
    local idleConnection
    local count, lastAttempt, detail = 0, -math.huge, nil
    local function refresh()
        if not ScreenGui.Parent then return end
        if not Config.AntiAFK then label.Text = "Anti-AFK | desligado"; return end
        if not idleConnection then label.Text = "Anti-AFK | indisponivel neste ambiente"; return end
        label.Text = "Anti-AFK | " .. (detail or "aguardando inatividade") .. " | sinais enviados: " .. tostring(count)
    end
    if okService and virtualUser then
        local okConnect, connection = pcall(function()
            return LocalPlayer.Idled:Connect(function()
                if not ScreenGui.Parent or not Config.AntiAFK then return end
                local now = os.clock()
                if now-lastAttempt < 15 then return end
                lastAttempt = now
                local ok = pcall(function()
                    virtualUser:CaptureController()
                    virtualUser:ClickButton2(Vector2.new(0,0))
                end)
                if ok then
                    count = count + 1
                    detail = "ultimo sinal: " .. os.date("%H:%M:%S")
                else
                    detail = "falha ao enviar sinal; confira compatibilidade"
                end
                refresh()
            end)
        end)
        if okConnect then idleConnection = connection end
    end
    row.MouseButton1Click:Connect(function() task.defer(refresh) end)
    ScreenGui.Destroying:Connect(function()
        if idleConnection then idleConnection:Disconnect(); idleConnection=nil end
    end)
    refresh()
end

Save.pronto = true
legenda(Pages.Farm,22,"V67 | NPC + rota manual de cura | temas na aba Visual",24)
Auto.telemetria=legenda(Pages.Farm,23,"Aguardando batalha",150)
local function telemetria(v)
    local t={}
    for i=1,4 do
        local r=v.cards[i]
        t[#t+1]=r and (i..": "..(r.name or "Golpe").." "..(r.raw or "PP ?").." | "..(r.effect~=nil and tostring(r.effect).."x" or "?").." | "..(r.effectSource or "?")) or (i..": --")
    end
    if v.menu then PP.monitor.Text="PP automatico | "..(v.ownName or "?").."\n"..table.concat(t,"\n") end
    Auto.telemetria.Text=(v.ownName or "?").." x "..(v.foeName or "?").."\n"..(v.ownTypes and table.concat(v.ownTypes,"/") or "?").." x "..(v.foeTypes and table.concat(v.foeTypes,"/") or "?").."\nHP: "..(v.ownHP or "?").."\n"..table.concat(t,"\n")
end
-- V58: reconhecimento de mochila, resultado e apelido por texto/glyphs.
-- Nenhum clique por coordenada previamente calibrada; controles precisam estar visiveis.
Captura.bolas={"pokeball","greatball","ultraball","premierball","luxuryball","duskball","quickball","timerball","repeatball","nestball","netball","healball","diveball","levelball","friendball","fastball","heavyball","loveball","lureball","moonball","dreamball","beastball","sportball","safariball"}
function Captura.textos(root)
    local out={}
    if not root or not Auto.visible(root) then return out end
    local function add(o)
        if (o:IsA("TextLabel") or o:IsA("TextButton")) and Auto.visible(o) and o.TextTransparency<1 and o.Text~="" then out[#out+1]=o.Text end
    end
    add(root)
    for _,o in ipairs(root:GetDescendants()) do add(o) end
    local glyph={}
    for _,line in ipairs(Auto.learnLines(root)) do glyph[#glyph+1]=line.text; out[#out+1]=line.text end
    if #glyph>1 then out[#out+1]=table.concat(glyph," ") end
    return out
end
function Captura.rotulo(txt)
    return (Captura.normalizar(txt):gsub("^%s+", ""))
end
function Captura.item(root,labels,isBall)
    if not Auto.visible(root) then return nil end
    local wanted={}; for i,n in ipairs(labels) do wanted[n]=i end
    local hits={}
    local function inspect(o)
        local r=Auto.nativeButton(o)
        if not r then return end
        local keys={o.Name,Auto.read(o) or ""}
        for _,t in ipairs(Captura.textos(o)) do keys[#keys+1]=t end
        -- A row may render its name beside its own Button, not inside it.
        local parent=o.Parent
        if o:IsA("GuiButton") and parent and parent~=root and parent:IsA("GuiObject") then
            local n=0
            for _,child in ipairs(parent:GetDescendants()) do if child:IsA("GuiButton") and Auto.visible(child) then n=n+1 end end
            if n==1 then for _,t in ipairs(Captura.textos(parent)) do keys[#keys+1]=t end; keys[#keys+1]=parent.Name end
        end
        local rank=nil
        local zero=false
        for _,raw in ipairs(keys) do
            local k=Captura.rotulo(raw)
            if isBall then
                if raw:lower():match("^%s*[x×]%s*0%s*$") or raw:lower():match("^%s*0%s*[x×]%s*$") then zero=true end
                if k:match("x0$") then zero=true end
                k=k:gsub("x%d+$", ""):gsub("^x%d+", ""):gsub("%d+$", "")
            end
            local m=wanted[k]
            if m and (not rank or m<rank) then rank=m end
        end
        if rank and not zero then
            local old=hits[r.o]
            if not old or rank<old.rank then hits[r.o]={r=r,rank=rank,label=labels[rank]} end
        end
    end
    for _,o in ipairs(root:GetDescendants()) do if o:IsA("GuiButton") then inspect(o) end end
    local best,ambiguous=nil,false
    for _,h in pairs(hits) do
        if not best or h.rank<best.rank then best=h; ambiguous=false
        elseif h.rank==best.rank then ambiguous=true end
    end
    if best and not ambiguous then return best.r,best.label end
end
-- V59: the question is in BattleMsg/ChatBox; the prompt contains only Yes/No.
function Captura.mensagem()
    local msgParts,promptParts={},{}
    local prompt=nil
    for _,layerName in ipairs({"FullScreenFrontGui","FrontGui"}) do
        local layer=PlayerGui:FindFirstChild(layerName)
        if layer then
            for _,o in ipairs(layer:GetDescendants()) do
                if Auto.visible(o) then
                    if o.Name=="BattleMsg" or o.Name=="ChatBox" then
                        for _,t in ipairs(Captura.textos(o)) do msgParts[#msgParts+1]=t end
                    elseif o.Name=="YesOrNoPrompt" then
                        if not prompt or layerName=="FrontGui" then prompt=o end
                    end
                end
            end
        end
    end
    for _,t in ipairs(Captura.textos(prompt)) do promptParts[#promptParts+1]=t end
    return Captura.rotulo(table.concat(msgParts," ")),Captura.rotulo(table.concat(promptParts," ")),prompt
end
function Captura.perguntaApelido(msg,promptText,key)
    local function check(t)
        -- Require the specific capture nickname question, not any Yes/No dialogue.
        local en="giveanicknametothe"..key.."youcaught"
        local pt="apelido"
        if key=="" then return false end
        return t:find(en,1,true)~=nil
            or (t:find("nickname",1,true)~=nil and t:find(key.."youcaught",1,true)~=nil)
            or (t:find(pt,1,true)~=nil and t:find(key,1,true)~=nil and (t:find("capturou",1,true)~=nil or t:find("capturado",1,true)~=nil or t:find("capturada",1,true)~=nil))
    end
    return check(msg) or check(promptText)
end
function Captura.botaoNao(prompt)
    if not Auto.visible(prompt) then return nil end
    local no=Auto.learnNo(prompt) or Auto.nativeButton(prompt:FindFirstChild("NoButton",true))
    if no then return no end
    return Captura.item(prompt,{"no","nobutton","nao"})
end
-- Resume a verified nickname dialogue even after re-executing the script.
function Captura.retomarApelido(now)
    if Captura.pendente or not Captura.ativa() or Heal.busy or Heal.hold then return false end
    local front=PlayerGui:FindFirstChild("FrontGui")
    local fs=PlayerGui:FindFirstChild("FullScreenFrontGui")
    local a=front and front:FindFirstChild("YesOrNoPrompt",true)
    local b=fs and fs:FindFirstChild("YesOrNoPrompt",true)
    if not Auto.visible(a) and not Auto.visible(b) then return false end
    local msg,pt,prompt=Captura.mensagem()
    if not Auto.visible(prompt) then return false end
    local v=Auto.get(true)
    local nome=Captura.base(v.foeName)
    if not nome or not Captura.perguntaApelido(msg,pt,Captura.normalizar(nome)) then
        nome=nil
        for _,n in ipairs(Captura.nomes) do
            if Captura.perguntaApelido(msg,pt,Captura.normalizar(n)) then nome=n; break end
        end
    end
    if not nome then return false end
    Captura.marcar(nome)
    Captura.pendente={nome=nome,key=Captura.normalizar(nome),phase="nickname",next=now,deadline=now+30,attempts=0}
    return true
end
function Captura.resultado(msg,prompt,key)
    if key=="" then return nil end
    local function contains(t,a) return t:find(a,1,true)~=nil end
    if contains(msg,key.."wascaught") or contains(msg,"youcaught"..key) or contains(msg,key.."foicapturado") or contains(msg,key.."foicapturada") then return "caught" end
    if Captura.perguntaApelido(msg,prompt,key) then return "caught" end
    if contains(msg,"brokefree") or contains(msg,"brokeout") or contains(msg,"appearedtobecaught") or contains(msg,"almosthadit") or contains(msg,"soclose") or contains(msg,"escapouda") then return "escaped" end
    if contains(msg,"trainerspokemon") or contains(msg,"trainerblocked") or contains(msg,"cantcatch") or contains(msg,"cannotcatch") or contains(msg,"notcatch") then return "invalid" end
end
function Captura.pausar(reason)
    Captura.pendente=nil
    Captura.runState=nil
    Captura.invalidKey=nil
    Config.FarmAtivo=false
    for _,render in ipairs(Save.visual.refresh) do pcall(render,false) end
    Captura.atualizarBolas("Captura pausada | "..reason)
    atualizarStatus("Captura | "..reason)
    Save.solicitar()
end
function Captura.tick(now)
    local p=Captura.pendente
    if not p then return false end
    local msg,promptText,prompt=Captura.mensagem()
    local v=Auto.get(true)
    local outcome=Captura.resultado(msg,promptText,p.key)
    if p.phase=="verify" and outcome=="caught" and (msg~=p.beforeMsg or promptText~=p.beforePrompt) then
        Captura.marcar(p.nome)
        p.phase="nickname"; p.next=now; p.deadline=now+30
        Captura.atualizarBolas("Capturado e marcado: "..p.nome)
        atualizarStatus("Capturado: "..p.nome.." | salvo na Pokedex")
    end
    if not Captura.ativa() then
        -- Preserve a throw awaiting its result while paused, but never send a new click.
        if p.phase~="verify" and p.phase~="nickname" then Captura.pendente=nil end
        return false
    end
    if p.phase=="nickname" then
        local isNick=Captura.perguntaApelido(msg,promptText,p.key)
        if Auto.visible(prompt) then
            p.noPromptSince=nil
            if isNick then
                p.sawNickname=true
                if Config.RecusarApelido and now>=p.next then
                    local no=Captura.botaoNao(prompt)
                    if no and Auto.partyClick(no) then
                        p.next=now+1.5; Auto.cache=nil
                        Captura.atualizarBolas("Capturado: "..p.nome.." | recusando apelido")
                        atualizarStatus("Captura | confirmando No")
                    else
                        p.next=now+.5
                        atualizarStatus("Captura | aguardando botao No")
                    end
                elseif not Config.RecusarApelido then
                    p.deadline=now+30
                    atualizarStatus("Captura | escolha manual do apelido")
                end
            else
                atualizarStatus("Captura | aguardando leitura da pergunta")
            end
        else
            p.noPromptSince=p.noPromptSince or now
            if (p.sawNickname and now-p.noPromptSince>=1.2)
                or ((v.fight or v.menu or not v.active) and not v.bag and not v.party and now-p.noPromptSince>=4) then
                Captura.pendente=nil; Auto.cache=nil; Auto.reset()
                Auto.guard.last=now; Auto.guard.menuSince=nil; Auto.guard.attempts=0
                Captura.atualizarBolas("Capturado e salvo: "..p.nome)
                atualizarStatus("Captura | seguindo farm")
                return false
            end
        end
        if now>p.deadline then Captura.pausar("capturado; botao No ou dialogo nao reconhecido") end
        return true
    end
    if p.phase=="verify" then
        if outcome=="invalid" and msg~=p.beforeMsg then
            if Captura.modoRun() then
                Captura.invalidKey=p.key
                Captura.pendente=nil; Auto.cache=nil
                atualizarStatus("Run | encontro nao capturavel: "..p.nome)
                return true
            end
            Captura.pausar("encontro nao capturavel; confira a batalha")
        elseif outcome=="escaped" and msg~=p.beforeMsg then p.failed=true
        end
        if Captura.pendente~=p then return true end
        if not v.fight and not v.menu and not v.bag then p.sawTurn=true end
        if v.fight or v.menu then
            if Captura.base(v.foeName) and Captura.normalizar(Captura.base(v.foeName))==p.key and not Auto.hasPrompt() and (p.failed or (p.sawTurn and now>=p.next and msg~=p.beforeMsg)) then
                p.phase="open"; p.deadline=now+18; p.next=now+.35; p.failed=nil; p.selected=nil; p.sawTurn=nil
            end
        end
        if now>p.deadline then Captura.pausar("resultado de "..p.nome.." nao confirmado; confira e marque se capturou") end
        return true
    end
    if now>p.deadline then Captura.pausar("mochila/bola/Use nao reconhecido; confira a tela"); return true end
    if now<p.next then return true end
    if Captura.selecionados[p.key] then Captura.pausar("alvo ja marcado; feche a mochila se aberta"); return true end
    if v.foeName and Captura.base(v.foeName) and Captura.normalizar(Captura.base(v.foeName))~=p.key then Captura.pausar("oponente mudou durante captura"); return true end
    if p.phase=="open" then
        if v.bag then p.phase="select"; p.next=now+.2
        elseif v.menu and v.cancel and Auto.click(v.cancel) then p.next=now+.55
        elseif v.bagButton and Auto.click(v.bagButton,true) then p.next=now+.6 end
    elseif p.phase=="select" and v.bag then
        local ball,label=Captura.item(v.bagRoot,Captura.bolas,true)
        if ball and Auto.click(ball,true) then
            p.selected=label; p.phase="use"; p.next=now+.45
            Captura.atualizarBolas("Mochila | "..label.." selecionada")
        else
            local pocket=Captura.item(v.bagRoot,{"pokeballs","pokeballspocket","balls","ballspocket","pokeballstab","balltab","pokeballpocket"})
            if pocket and now>=(p.pocketNext or 0) and Auto.click(pocket,true) then p.pocketNext=now+2; p.next=now+.55 end
        end
    elseif p.phase=="use" and v.bag then
        local use=Captura.item(v.bagRoot,{"use","usebutton","usar","throw","throwbutton"})
        if use and Auto.click(use,true) then
            p.beforeMsg=msg; p.beforePrompt=promptText; p.sawTurn=nil; p.phase="verify"; p.next=now+5; p.deadline=now+35; p.attempts=p.attempts+1
            Captura.ultimo=now
            Captura.atualizarBolas("Tentativa "..p.attempts.." | "..(p.selected or "bola").." | aguardando resultado")
        end
    end
    Auto.cache=nil
    return true
end

-- V60: Run e uma acao exclusiva. Nunca usa coordenadas fixas nem fallback de ataque.
function Captura.runAuthorized(inst,x,y)
    if not Captura.ativa() or not Captura.modoRun() or Captura.pendente or Auto.hasPrompt() then return false end
    local v=Auto.get(true)
    local key=Captura.normalizar(Captura.base(v.foeName))
    if key=="" or not (Captura.selecionados[key] or Captura.invalidKey==key) then return false end
    if not v.run or v.run.o~=inst or v.party or v.bag or v.menu or v.hpState=="dead" then return false end
    if not Captura.runAtPoint(x,y) then return false end
    local gx,gy=paraCoordGui(x,y)
    for _,o in ipairs(PlayerGui:GetGuiObjectsAtPosition(gx,gy)) do
        if estaVisivel(o) and o:IsA("GuiButton") and o.Active and o.Interactable then
            if o==inst or o:IsDescendantOf(inst) then return true end
            -- Alguns layouts tem o mesmo controle dentro de um GuiButton pai.
            if inst:IsDescendantOf(o) and not o:IsDescendantOf(ScreenGui) then continue end
            return false
        end
    end
    return false
end
function Captura.runStep(v,now,nome)
    local key=Captura.normalizar(nome)
    local st=Captura.runState
    if not st or st.key~=key then
        st={key=key,attempts=0,next=0,started=now}; Captura.runState=st
    end
    if Auto.hasPrompt() then atualizarStatus("Run | aguardando dialogo"); return true end
    if now<st.next then atualizarStatus("Run | aguardando fim do encontro: "..nome); return true end
    if st.attempts>=3 or now-st.started>30 then
        Captura.pausar("Run sem confirmacao: "..nome.." | confira se pode fugir")
        return true
    end
    if v.menu then
        if v.cancel and Auto.partyClick(v.cancel) then st.next=now+.75; Auto.cache=nil end
        atualizarStatus("Run | fechando menu de golpes")
        return true
    end
    if not v.run then atualizarStatus("Run | aguardando botao nativo"); return true end
    if Auto.click(v.run,"run") then
        st.attempts=st.attempts+1; st.next=os.clock()+3; Auto.cache=nil
        atualizarStatus("Run | fugindo de "..nome.." ("..st.attempts.."/3)")
    else
        st.next=now+.6
        atualizarStatus("Run | controle bloqueado; mova o painel se necessario")
    end
    return true
end

-- V61: ciclo de revanche. A selecao explicita evita trocar de treinador.
-- Somente interacao visual; nao dispara eventos de servidor diretamente.
Auto.npc={phase="idle",count=0,next=0,attempts=0,started=0}
function Auto.npcStatus(msg)
    local n=Auto.npc
    local label=(n.target and n.target.Name or "nenhum")
    if Auto.npcLabel then Auto.npcLabel.Text="NPC: "..label.." | batalhas encerradas: "..n.count.."\n"..msg end
    atualizarStatus("NPC | "..msg)
end
function Auto.npcReset()
    local n=Auto.npc
    n.phase="idle"; n.next=0; n.attempts=0; n.openAttempts=0; n.started=0; n.lastText=nil; n.textSince=nil; n.lastAdvance=nil; n.endedAt=nil; n.clicked=false; n.postSpeech=nil
end
function Auto.npcStop(msg)
    local n=Auto.npc
    n.phase="hold"
    Auto.npcStatus(msg.." | desligue Farm Geral para liberar")
    return true
end
function Auto.npcChoose()
    if Config.FarmAtivo or Heal.busy or calibrandoChave then
        Auto.npcStatus("Desligue Farm Geral antes de selecionar"); return
    end
    local target=LocalPlayer:GetMouse().Target
    if not target or not target:IsDescendantOf(Workspace) then Auto.npcStatus("Aponte o mouse para o treinador"); return end
    local model=nil
    local current=target:FindFirstAncestorOfClass("Model")
    for _=1,4 do
        if not current or current==Workspace then break end
        if current:IsA("Model") and (current:FindFirstChild("Head") or current:FindFirstChildOfClass("Humanoid")) then model=current; break end
        current=current.Parent
    end
    if not model or Players:GetPlayerFromCharacter(model) or (LocalPlayer.Character and target:IsDescendantOf(LocalPlayer.Character)) then
        Auto.npcStatus("Selecione um modelo de NPC, nao um jogador"); return
    end
    local c=LocalPlayer.Character; local r=c and c:FindFirstChild("HumanoidRootPart")
    if not r or (r.Position-target.Position).Magnitude>12 then Auto.npcStatus("Aproxime-se do treinador antes de marcar"); return end
    Auto.npc.target=model; Auto.npc.part=target; Auto.npc.count=0; Auto.npcReset()
    local mouse=LocalPlayer:GetMouse()
    local hit=mouse.Hit.Position
    Auto.npc.localHit=target.CFrame:PointToObjectSpace(hit)
    Auto.npcStatus("Selecionado. Ligue Modo NPC + Farm Geral")
end
Auto.npc.connection=UserInputService.InputBegan:Connect(function(input,processed)
    if input.KeyCode==Enum.KeyCode.F8 and ScreenGui.Parent and not UserInputService:GetFocusedTextBox() then Auto.npcChoose() end
end)
ScreenGui.Destroying:Connect(function() if Auto.npc.connection then Auto.npc.connection:Disconnect() end end)
function Auto.npcSeeBattle(v)
    if not Config.FarmNPC then return end
    local n=Auto.npc
    if v.active and n.phase~="hold" then n.phase="battle"; n.next=0; n.attempts=0; n.endedAt=nil end
end
-- V62: the optional switch before the opponent sends a new Pokemon is not
-- the mandatory replacement of our own fainted Pokemon. Never answer NO to
-- arbitrary questions, learning confirmations, healing or nickname dialogs.
function Auto.dialogParts(root)
    local out={}
    if not Auto.visible(root) then return out end
    local all=Captura.textos(root)
    local joined=table.concat(all," ")
    if joined~="" then all[#all+1]=joined end
    for _,raw in ipairs(all) do
        local t=tostring(raw):lower():gsub("é","e"):gsub("ã","a"):gsub("ó","o"):gsub("ê","e"):gsub("í","i"):gsub("[%s%p]","")
        -- Preserve unknown glyphs as wildcards instead of dropping them.
        local w=tostring(raw):lower():gsub("é","e"):gsub("ã","a"):gsub("ó","o"):gsub("ê","e"):gsub("í","i"):gsub("[^%w?]","")
        if t~="" then out[#out+1]=t end
        if w~=t then out[#out+1]=w end
    end
    local glyph=Auto.learnText(root):gsub("[^%w?]","")
    if glyph~="" then out[#out+1]=glyph end
    return out
end
function Auto.dialogMatch(parts,phrases)
    for _,text in ipairs(parts) do
        for _,phrase in ipairs(phrases) do
            if text:find(phrase,1,true) then return true end
            if #text>=#phrase and text:find("?",1,true) then
                for i=1,#text-#phrase+1 do
                    if Auto.learnWordMatch(text:sub(i,i+#phrase-1),phrase) then return true end
                end
            end
        end
    end
    return false
end
function Auto.dialogRoots()
    local prompt,chat=nil,nil
    local parts={}
    for _,name in ipairs({"FrontGui","FullScreenFrontGui"}) do
        local root=PlayerGui:FindFirstChild(name)
        if root then
            for _,o in ipairs(root:GetDescendants()) do
                if (o.Name=="YesOrNoPrompt" or o.Name=="ChatBox" or o.Name=="BattleMsg") and Auto.visible(o) then
                    if o.Name=="YesOrNoPrompt" then prompt=prompt or o
                    else
                        if o.Name=="ChatBox" then chat=chat or o end
                        for _,t in ipairs(Auto.dialogParts(o)) do parts[#parts+1]=t end
                    end
                end
            end
        end
    end
    if prompt then for _,t in ipairs(Auto.dialogParts(prompt)) do parts[#parts+1]=t end end
    return prompt,chat,parts
end
-- V64: the same prompt can render its labels as image glyphs. Resolve the
-- named button first, then a verified vertical pair inside the prompt itself.
function Auto.npcChoice(prompt, wantYes)
    if not Auto.visible(prompt) then return nil end
    local name=wantYes and "YesButton" or "NoButton"
    local r=Auto.nativeButton(prompt:FindFirstChild(name,true))
    if r then return r end
    if wantYes then r=Captura.item(prompt,{"yes","yesbutton","sim"}) else r=Captura.botaoNao(prompt) end
    if r then return r end
    local buttons={}
    local bounds=Auto.rect(prompt)
    for _,o in ipairs(prompt:GetDescendants()) do
        if o:IsA("GuiButton") and Auto.visible(o) and o.Active and o.Interactable then
            local b=Auto.rect(o)
            if b.w>=bounds.w*.45 and b.h>=bounds.h*.20 and b.h<=bounds.h*.65 then
                buttons[#buttons+1]=b
            end
        end
    end
    if #buttons~=2 then return nil end
    table.sort(buttons,function(a,b) return a.y<b.y end)
    local a,b=buttons[1],buttons[2]
    if math.abs(a.x-b.x)>bounds.w*.25 or b.y-a.y<bounds.h*.20 then return nil end
    return wantYes and a or b
end
function Auto.optionalSwitchTick(now)
    local prompt,_,parts=Auto.dialogRoots()
    if not prompt then Auto.switchNo=nil; return false end
    local v=Auto.get(true)
    if not (v.active or v.hpState=="alive" or Auto.npc.phase=="battle" or (emBatalhaConfirmada and now-ultimoSinalBatalha<12)) then return false end
    -- Explicit forced fainted replacement must continue through the regular team routine.
    if v.hpState=="dead" then return false end
    local matches=Auto.dialogMatch(parts,{"wouldyouliketoswitchpokemon","wouldyouliketoswitchyourpokemon","wouldyouliketoswitchyour","wouldyouliketochangepokemon","doyouwanttoswitchpokemon","doyouwanttoswitchyourpokemon","wouldyouliketoswitch","doyouwanttoswitch","wouldyouliketochangeyourpokemon","willyouswitchyourmonster","switchyourmonster","switchyourmon","willyouswitch","willyouchangeyourpokemon","willyouswitchyourpokemon","willyouswitchpokemon","desejatrocardepokemon","quertrocardepokemon","gostariadetrocardepokemon","desejatrocarseupokemon","quertrocarseupokemon"})
    if not matches then
        Auto.switchNo=nil
        if Auto.learnLabel and (v.active or emBatalhaConfirmada) then
            Auto.learnLabel.Text="Pergunta: "..table.concat(parts," | "):sub(1,160)
        end
        return false
    end
    local no=Auto.npcChoice(prompt,false)
    if not no then atualizarStatus("Troca opcional | aguardando NO"); return true end
    local q=Auto.switchNo
    if not q or q.prompt~=prompt then q={prompt=prompt,next=0,attempts=0}; Auto.switchNo=q end
    emBatalhaConfirmada=true; ultimoSinalBatalha=now
    if now<q.next then return true end
    if q.attempts>=3 then atualizarStatus("Troca opcional | NO sem resposta; confira dialogo"); return true end
    if Auto.partyClick(no) then
        q.attempts=q.attempts+1; q.next=os.clock()+1.5; Auto.cache=nil
        Auto.guard.last=os.clock(); Auto.guard.hold=nil
        Auto.note("troca_opcional","NO enviado")
        atualizarStatus("Troca opcional | NO | mantendo Pokemon atual")
    else q.next=now+.75; atualizarStatus("Troca opcional | clique NO bloqueado") end
    return true
end
-- V65.1: a fala final do treinador ainda pode manter UserHealthGui visivel.
-- Trate essa transicao antes do roteador de batalha, sem alterar o modo NPC V64.
function Auto.npcPostDialogueTick(now)
    local n=Auto.npc
    if not (Config.FarmAtivo and Config.FarmNPC and Config.AutoBatalha)
        or calibrandoChave or Heal.busy or Heal.hold or n.phase=="hold" then
        n.postSpeech=nil
        return false
    end
    if n.phase~="battle" and n.phase~="post" then
        n.postSpeech=nil
        return false
    end

    local prompt,chat,parts=Auto.dialogRoots()
    -- Nunca clicar em perguntas Yes/No nem nos menus de equipe/mochila.
    if prompt or not chat then n.postSpeech=nil; return false end
    local v=Auto.get(true)
    if v.party or v.bag or v.menu or v.fight or v.run or v.struggle
        or v.hpState=="dead" or Auto.healthVisible(v.foe) then
        n.postSpeech=nil
        return false
    end

    local arrow=nil
    for _,name in ipairs({"FrontGui","FullScreenFrontGui"}) do
        local root=PlayerGui:FindFirstChild(name)
        if root then
            for _,o in ipairs(root:GetDescendants()) do
                if o.Name=="ChatArrowPointer" and Auto.visible(o)
                    and (not o:IsA("ImageLabel") or o.ImageTransparency<.99)
                    and (not o:IsA("ImageButton") or o.ImageTransparency<.99) then
                    arrow=o; break
                end
            end
        end
        if arrow then break end
    end

    local ending=Auto.dialogMatch(parts,{
        "thatwasperfectexceptthepartwhereilost",
        "exceptthepartwhereilost","whereilost"
    })
    -- A seta nativa de continuar tambem cobre outras falas finais do NPC
    -- quando nao existem oponente nem controles de combate.
    if not ending and not arrow then n.postSpeech=nil; return false end
    local signature=table.concat(parts,"|")
    local q=n.postSpeech
    if not q or q.chat~=chat or q.signature~=signature then
        q={chat=chat,signature=signature,since=now,next=0,tries=0}
        n.postSpeech=q
    end
    Auto.guard.last=now
    Auto.guard.attempts=0
    if now-q.since<.65 or now<q.next then return true end
    if q.tries>=6 then
        Auto.npcStatus("Dialogo final sem resposta | avance manualmente")
        return true
    end
    -- Alterna seta e caixa de fala; somente depois de verificar o dialogo.
    local target=(arrow and q.tries%2==0) and arrow or chat
    q.tries=q.tries+1
    if Auto.partyClick(Auto.rect(target)) then
        q.next=os.clock()+1.25
        Auto.cache=nil
        Auto.npcStatus("Encerrando fala do treinador | tentativa "..q.tries)
    else
        q.next=now+.8
        Auto.npcStatus("Dialogo final | clique bloqueado")
    end
    return true
end

function Auto.npcTick(now)
    local n=Auto.npc
    if not Config.FarmNPC then Auto.npcReset(); return false end
    Auto.mapWalk={}
    if n.phase=="hold" then return true end
    if not Config.AutoBatalha then Auto.npcStatus("Ative Auto Batalha"); return true end
    if not n.target or not n.target:IsDescendantOf(Workspace) then Auto.npcStatus("NPC nao selecionado ou descarregado. Pause e marque com F8"); return true end
    local f=PlayerGui:FindFirstChild("FrontGui")
    local prompt,chat,parts=Auto.dialogRoots()
    if n.phase=="battle" then
        n.count=n.count+1; n.phase="post"; n.clicked=false; n.started=now; n.next=now+1.5
        n.lastText=nil; n.textSince=nil; n.attempts=0
    end
    if now<n.next then return true end
    local main=PlayerGui:FindFirstChild("MainGui")
    local menu=main and main:FindFirstChild("Menu")
    if n.phase=="post" or n.phase=="dialog" or n.phase=="opening" or n.phase=="accepted" then
        if now-n.started>40 then return Auto.npcStop("Tempo limite de dialogo ou inicio da revanche") end
        if prompt then
            local challenge=Auto.dialogMatch(parts,{"wouldyouliketobattle","doyouwanttobattle","wanttobattle","wouldyouliketofight","doyouwanttofight","willyoubattle","wanttofight","wanttohaveabattle","readyforabattle","readytobattle","wantarematch","wouldyoulikearematch","battleagain","battlemeagain","rematch","batalhardenovo","batalharnovamente","querbatalhar","revanche","desejabatalhar"})
            if not challenge then
                Auto.npcStatus("Pergunta nao reconhecida: "..table.concat(parts," "):sub(1,100)); return true
            end
            if n.phase=="post" then n.phase="dialog"; n.started=now end
            local yes=Auto.npcChoice(prompt,true)
            if not yes then Auto.npcStatus("Aguardando botao YES reconhecido"); return true end
            if n.attempts>=3 then return Auto.npcStop("YES nao confirmou a batalha") end
            if Auto.partyClick(yes) then n.attempts=n.attempts+1; n.phase="accepted"; n.next=os.clock()+2.5; Auto.cache=nil
            else n.next=now+.75 end
            Auto.npcStatus("YES | aguardando batalha | tentativa "..n.attempts)
            return true
        end
        if chat then
            if n.phase=="opening" then n.phase="dialog"; n.attempts=0 end
            local text=table.concat(Auto.dialogParts(chat)," ")
            if text~=n.lastText then n.lastText=text; n.textSince=now end
            if not n.textSince then n.textSince=now end
            if now-n.textSince<.8 then return true end
            local arrow=f and f:FindFirstChild("ChatArrowPointer")
            local target=Auto.visible(arrow) and arrow or chat
            if Auto.partyClick(Auto.rect(target)) then n.next=os.clock()+1.4 else n.next=now+.5 end
            Auto.npcStatus("Avancando dialogo do treinador")
            return true
        end
        if n.phase=="post" then
            Auto.npcReset(); n.next=now+1.5; Auto.npcStatus("Batalha encerrada | preparando revanche"); return true
        end
        if n.phase=="opening" and now-n.started>=4 then
            n.openAttempts=(n.openAttempts or 0)+1
            if n.openAttempts>=6 then return Auto.npcStop("NPC nao abriu conversa apos 6 cliques") end
            n.phase="idle"; n.next=now+1
            return true
        end
        Auto.npcStatus("Aguardando batalha ou fim do dialogo")
        return true
    end
    if prompt or chat then
        if Auto.dialogMatch(parts,{"wouldyouliketobattle","doyouwanttobattle","wanttobattle","rematch","battleagain","battlemeagain","querbatalhar","revanche","batalharnovamente"}) then
            n.phase="dialog"; n.started=now; n.next=now; n.attempts=0
            return true
        end
        if chat and not prompt then
            local r=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if r and n.part and n.part.Parent and (n.part.Position-r.Position).Magnitude<=10 then
                n.phase="dialog"; n.started=now; n.next=now; n.attempts=0; return true
            end
        end
        Auto.npcStatus("Dialogo aberto antes do ciclo | confirme a primeira revanche manualmente")
        return true
    end
    local view=Auto.get(true)
    if view.active or view.party or view.bag then Auto.npcStatus("Aguardando mapa livre"); return true end
    local c=LocalPlayer.Character; local h=c and c:FindFirstChildOfClass("Humanoid"); local r=c and c:FindFirstChild("HumanoidRootPart")
    if not h or not r or h.Health<=0 then Auto.npcStatus("Aguardando personagem"); return true end
    local part=n.part
    if not part or not part:IsA("BasePart") or not part:IsDescendantOf(n.target) then return Auto.npcStop("NPC mudou; selecione novamente") end
    if (part.Position-r.Position).Magnitude>10 then Auto.npcStatus("Aproxime-se do NPC selecionado"); return true end
    local cam=Workspace.CurrentCamera
    if not cam then return true end
    local vp=cam.ViewportSize
    local inset=GuiService:GetGuiInset()
    local candidates={part}
    for _,name in ipairs({"Head","HumanoidRootPart","Torso","UpperTorso"}) do
        local item=n.target:FindFirstChild(name,true)
        if item and item:IsA("BasePart") and item~=part then candidates[#candidates+1]=item end
    end
    local first=((n.openAttempts or 0)%#candidates)+1
    for i=1,#candidates do
        local candidate=candidates[((first+i-2)%#candidates)+1]
        local world=candidate.Position
        if candidate==part and n.localHit then world=part.CFrame:PointToWorldSpace(n.localHit) end
        local pos,on=cam:WorldToViewportPoint(world)
        if on and pos.Z>0 then
            local offsets={inset,Vector2.new(0,0),-inset}
            for _,offset in ipairs(offsets) do
                local x,y=math.floor(pos.X+offset.X),math.floor(pos.Y+offset.Y)
                local covered=false
                if MainFrame.Visible then
                    local p,z=MainFrame.AbsolutePosition,MainFrame.AbsoluteSize
                    covered=x>=p.X and x<=p.X+z.X and y>=p.Y and y<=p.Y+z.Y
                end
                if not covered and x>1 and y>1 and x<vp.X-1 and y<vp.Y-1 then
                    if not Config.FarmAtivo or not Config.FarmNPC or not ScreenGui.Parent or Heal.busy then return true end
                    local fresh=Auto.get(true)
                    local modal,chatNow=Auto.dialogRoots()
                    if fresh.active or fresh.party or fresh.bag or modal or chatNow then
                        n.phase="opening"; n.started=os.clock(); n.next=n.started+.4; return true
                    end
                    -- The projection is recalculated for the selected trainer after
                    -- every battle. Don't require GetMouse().Target to update from VIM.
                    local offsetIndex=((n.openAttempts or 0)%#offsets)+1
                    if offset==offsets[offsetIndex] then
                        if clicarCoordenadaJanela(x,y,nil,false) then
                            n.phase="opening"; n.clicked=true; n.started=os.clock(); n.next=n.started+.65
                            n.lastText=nil; n.textSince=nil
                            Auto.npcStatus("Clique enviado ao treinador | aguardando conversa")
                            Auto.note("npc","clique visual no NPC selecionado")
                            return true
                        end
                    end
                end
            end
        end
    end
    n.next=os.clock()+1
    Auto.npcStatus("NPC fora da tela ou painel encobrindo | ajuste camera e minimize painel")
    return true
end

-- V57: uma excecao fora do pcall de batalha nao deve matar a rotina inteira.
Auto.loop={phase="inicio",errors=0,last=os.clock()}
function Auto.runIteration()
        Auto.loop.phase="estatisticas"
        Auto.updateStats(os.clock(),Config.FarmAtivo and not Auto.guard.hold and not Heal.hold and not calibrandoChave and not Heal.routeDraft)
        if Heal.routeDraft or Heal.doorDraft then task.wait(.2); return end
        Auto.loop.phase="captura"
        if not Captura.pendente then Captura.retomarApelido(os.clock()) end
        if Captura.pendente and Captura.tick(os.clock()) then task.wait(.12); return end
        Auto.loop.phase="troca opcional"
        if Config.FarmAtivo and Config.AutoBatalha and not calibrandoChave and not Heal.busy and not Heal.hold then
            if Auto.optionalSwitchTick(os.clock()) then task.wait(.18); return end
        else Auto.switchNo=nil end
        Auto.loop.phase="aprendizado"
        if Config.FarmAtivo and not calibrandoChave and not Heal.busy then
            -- Let a recognized learning screen recover even after the watchdog paused combat.
            local wasHeld=Auto.guard.hold
            local learnOk,learning=pcall(Auto.learnTick,os.clock())
            if not learnOk then atualizarStatus("Aprendizado: erro | "..tostring(learning)); task.wait(.5); return end
            if learning then
                if wasHeld and Auto.learnUI.lastPhase=="giveup" and Auto.learnUI.lastAction then Auto.guard.hold=nil end
                task.wait(.2); return
            end
        end
        Auto.loop.phase="dialogo final NPC"
        if Auto.npcPostDialogueTick(os.clock()) then task.wait(.18); return end
        if Auto.guard.hold and Config.FarmAtivo and not calibrandoChave and not Heal.hold then
            local now=os.clock()
            if not Auto.resumeGuard(now,Auto.get()) then
                atualizarStatus("Monitor | nova leitura em "..math.max(0,math.ceil((Auto.guard.retryAt or now)-now)).."s | "..tostring(Auto.guard.hold))
                Auto.mapWalk={}; task.wait(.4); return
            end
        end
        Auto.loop.phase="cura"
        local healOk,blocked=true,false
        if not Auto.item and not Auto.itemHold then healOk,blocked=pcall(Heal.tick) end
        if not healOk then ScreenGui:SetAttribute("HealBusy",false); Heal.busy=false; Heal.hold=true; Heal.token=Heal.token+1; MainFrame.Visible=true; atualizarStatus("Erro na cura | "..tostring(blocked)); task.wait(.5); return end
        if blocked then
            Auto.mapWalk={}
            if Heal.routeDraft then atualizarStatus("Rota manual | gravacao em andamento") elseif Heal.hold then atualizarStatus("Cura bloqueada | libere na aba Cura") end
            task.wait(.2); return
        end
        if not Config.FarmAtivo or calibrandoChave then
            Auto.npcReset()
            Captura.runState=nil; Captura.invalidKey=nil
            if Auto.item then Auto.itemFail("farm pausado durante uso de item") end
            Auto.mapWalk={}
            Auto.reset(); Auto.strategy.ppObservation=nil; Auto.strategy.selected=nil; Auto.strategy.request=nil; Auto.strategy.selectionWait=nil
            Auto.guard.inBattle=false; Auto.guard.values={}; Auto.guard.attempts=0; Auto.guard.last=os.clock(); Auto.guard.menu=nil; Auto.guard.menuSince=nil; Auto.guard.counted=false; Auto.guard.hold=nil; Auto.guard.retryAt=nil; Auto.guard.holdCount=0
            task.wait(.20); return
        end
        Auto.loop.phase="batalha/mapa"
        local ok,err=pcall(function()
            local agora=os.clock()
            local v=Auto.get()
            Auto.npcSeeBattle(v)
            if not Config.FarmNPC and Auto.npc.phase~="idle" then Auto.npcReset() end
            if not Captura.modoRun() then Captura.runState=nil; Captura.invalidKey=nil end
            if not (v.active or v.party or v.bag) and (not emBatalhaConfirmada or agora-ultimoSinalBatalha>=3) then
                Captura.runState=nil; Captura.invalidKey=nil
            end
            if v.ownName and Auto.lastOwn~=v.ownName then Auto.reset(); Auto.lastOwn=v.ownName end
            if v.foeName and Auto.lastFoe~=v.foeName then
                Auto.reset(); Auto.lastFoe=v.foeName
                local key=Captura.normalizar(Captura.base(v.foeName))
                if key~="" and Captura.invalidKey and Captura.invalidKey~=key then Captura.invalidKey=nil end
                if key~="" and Captura.runState and Captura.runState.key~=key then Captura.runState=nil end
            end
            telemetria(v)
            Auto.rememberMoves(v)
            local st=Auto.strategy
            if Config.HealNeed then Auto.healReason=Auto.healReason or Heal.need(v,agora) else Auto.healReason=nil end
            if Auto.guardTick(v,agora) then return end
            if v.hpState=="alive" and Auto.nameKey(v.ownName) and Auto.nameKey(v.ownName)==Auto.nameKey(Config.XPTarget) then st.xpSeen=true end
            if Auto.item or Auto.itemHold then if Auto.itemTick(v) then return end end
            local ownKey=Auto.nameKey(v.ownName) or v.ownName
            Auto.clearRecoveredPP(v,st,ownKey)
            if ownKey and v.hpState and not v.party then Auto.observedParty[ownKey]={name=v.ownName,state=v.hpState,time=agora} end
            if not v.party then st.returnTeam=nil end
            if not v.party and v.ownName and v.hpState then
                st.lastField={name=v.ownName,hp=v.hpState,types=v.ownTypes,foe=v.foeTypes}
            end
            if v.hpState=="dead" then st.death=v.ownName or (st.lastField and st.lastField.name) or "?" elseif v.hpState=="alive" and not v.party and not st.verify then st.death=nil end
            if Auto.verifySwitch(v) then return end
            if v.active or v.party or v.bag or st.request then
                Auto.mapWalk={}
                if v.active or st.request or st.death then emBatalhaConfirmada=true; ultimoSinalBatalha=agora end
                local c=LocalPlayer.Character
                local h=c and c:FindFirstChildOfClass("Humanoid")
                local r=c and c:FindFirstChild("HumanoidRootPart")
                if h and r then h:MoveTo(r.Position) end
                if v.party then
                    Auto.reset()
                    if Config.AutoTroca then Auto.teamSwitch(v) else atualizarStatus("Equipe aberta | manual") end
                    task.wait(.6); return
                end
                if v.bag then atualizarStatus("Mochila aberta | aguardando fechamento"); return end
                if v.hpState=="dead" then
                    Auto.reset()
                    if Config.AutoTroca then
                        if st.request and st.request.mode~="death" then st.request=nil end
                        if not st.request and agora>=st.nextTry then st.request={mode="death",own=v.ownName,foe=v.foeTypes,time=agora} end
                        if st.request then Auto.driveTeamOpen(); return end
                    end
                    atualizarStatus("0 HP | aguardando equipe para troca")
                    return
                end
                if st.request then Auto.driveTeamOpen(); return end
                if Auto.resolve(v,false,true) then atualizarStatus("Aguardando resposta do golpe"); return end
                if Captura.modoRun() then
                    local nome=Captura.base(v.foeName)
                    if not nome then atualizarStatus("Captura | aguardando nome legivel do oponente"); return end
                    local key=Captura.normalizar(nome)
                    if key=="" then atualizarStatus("Captura | nome invalido"); return end
                    if Captura.selecionados[key] or Captura.invalidKey==key then
                        Captura.runStep(v,agora,nome)
                    elseif (v.fight or v.menu or v.run) and not Auto.hasPrompt() then
                        Captura.runState=nil
                        if agora-ultimoAtaque>=1.15 then Captura.tentar(nome,v.menu) end
                    else
                        atualizarStatus("Captura | aguardando menu: "..nome)
                    end
                    return -- exclusivo: nao cai em Fight, golpes, Struggle ou troca estrategica
                end
                if Config.AutoCaptura and capturaLiberada() and (v.fight or v.menu) then
                    local alvo=Captura.alvo(v)
                    if not Captura.base(v.foeName) then atualizarStatus("Captura | aguardando nome legivel do oponente"); return end
                    if alvo then
                        if agora-ultimoAtaque>=1.15 then Captura.tentar(alvo,v.menu) end
                        return -- nunca atacar um alvo novo enquanto captura aguarda
                    end
                end
                if not Config.AutoBatalha then atualizarStatus("Batalha manual"); return end
                if Auto.itemTick(v) then return end
                if Auto.maybeOpenPPTeam(v) then if st.request then Auto.driveTeamOpen() end; return end
                if Auto.xpRequest(v) then if st.request then Auto.driveTeamOpen() end; return end
                if Auto.maybeOpenTeam(v) then if st.request then Auto.driveTeamOpen() end; return end
                if v.struggle and not v.menu then
                    if agora-ultimoAtaque>=1.15 and Auto.click(v.struggle) then ultimoAtaque=os.clock(); atualizarStatus("Struggle | ultima alternativa") end
                elseif v.menu then
                    if agora-ultimoAtaque>=1.15 then
                        local fresh=Auto.get(true)
                        if fresh.menu and not fresh.party and not fresh.bag and fresh.ownName==v.ownName and fresh.foeName==v.foeName then
                            if Auto.attack(fresh) then ultimoAtaque=os.clock() end
                        end
                    end
                elseif v.fight then
                    if agora-ultimoFight>=1.3 and Auto.partyClick(v.fight) then ultimoFight=os.clock(); atualizarStatus("Fight | abrindo golpes") end
                else
                    local front=PlayerGui:FindFirstChild("FrontGui")
                    local prompt=front and front:FindFirstChild("YesOrNoPrompt",true)
                    if prompt and Auto.visible(prompt) then
                        atualizarStatus("Pergunta nao reconhecida | ver aba IA")
                        if Auto.learnLabel then
                            local fs=PlayerGui:FindFirstChild("FullScreenFrontGui")
                            local msg=fs and fs:FindFirstChild("BattleMsg",true)
                            Auto.learnLabel.Text="Leitura: "..(msg and Auto.learnText(msg) or "sem BattleMsg")
                        end
                    else atualizarStatus("Turno em processamento") end
                end
                return
            end
            if emBatalhaConfirmada and agora-ultimoSinalBatalha<3 then atualizarStatus("Aguardando fim da batalha"); return end
            if emBatalhaConfirmada then Auto.reset(); Auto.resetStrategy(); ultimoFight=-math.huge; ultimoAtaque=-math.huge end
            emBatalhaConfirmada=false
            if Config.FarmNPC and Auto.npcTick(agora) then return end
            if Auto.hasPrompt() then Auto.mapWalk={}; atualizarStatus("Mapa | aguardando dialogo do jogo"); return end
            if Config.AndarMato then
                local c=LocalPlayer.Character
                local h=c and c:FindFirstChildOfClass("Humanoid")
                local r=c and c:FindFirstChild("HumanoidRootPart")
                if h and r then patrulharMato(h,r) else Auto.mapWalk={}; atualizarStatus("Mapa | aguardando personagem") end
            else Auto.mapWalk={}; atualizarStatus("Parado no mapa") end
        end)
        if not ok then
            Auto.guard.errors=(Auto.guard.errors or 0)+1
            Auto.note("erro_batalha_mapa",err); atualizarStatus("Erro: "..tostring(err)); task.wait(.5)
            if Config.Watchdog and Auto.guard.errors>=3 then Auto.guardPause("3 erros consecutivos: "..tostring(err):sub(1,150)) end
        else Auto.guard.errors=0 end
end
 task.spawn(function()
    while ScreenGui.Parent do
        Auto.loop.last=os.clock()
        local ok,err=pcall(Auto.runIteration)
        if not ok then
            Auto.loop.errors=Auto.loop.errors+1
            Auto.loop.error=tostring(err):sub(1,300)
            Auto.note("erro_ciclo",Auto.loop.phase.." | "..Auto.loop.error); atualizarStatus("Erro no ciclo | "..Auto.loop.phase.." | "..Auto.loop.error)
            if Config.Watchdog and Auto.loop.errors>=3 then Auto.guardPause("erro no ciclo: "..Auto.loop.phase.." | "..Auto.loop.error) end
            task.wait(.8)
        else Auto.loop.errors=0 end
        if Auto.loop.lastStatus~=statusAtual then
            Auto.loop.lastStatus=statusAtual
            if os.clock()-(Auto.loop.loggedAt or -math.huge)>=1 then
                Auto.note(Auto.loop.phase,statusAtual); Auto.loop.loggedAt=os.clock()
            end
        end
        task.wait(.12)
    end
end)
