extends RefCounted
class_name CampaignContent

# Conteudo narrativo e de encontros. Inimigos comuns usam somente ataques basicos;
# padroes especiais pertencem a minibosses e chefes.
const REGIONS := {
	1: {"name":"Floresta das Raizes","theme":"Uma floresta antiga cujas raizes guardam memórias de um reino desaparecido.","common":["Slime Musgoso","Goblin Batedor","Lobo Cinzento","Cogumelo Esporifero","Rastejante de Musgo","Arqueiro Espinho-Seco","Vespa Zumbidora","Flor Carnivora","Guardiao de Tronco"],"miniboss":"Sentinela do Carvalho Oco","boss":"Guardiao da Raiz Antiga","loot":["Coração de Seiva Negra","Garra de Raiz"],"routes":[2,3],"route_text":{"Coração de Seiva Negra":"A seiva pulsa e aponta para o Pântano dos Esporos.","Garra de Raiz":"A garra abre uma passagem subterrânea para as Minas da Ferrugem."}},
	2: {"name":"Pantano dos Esporos","theme":"Um brejo coberto por neblina violeta, onde fungos repetem vozes de viajantes.","common":["Sapo de Lodo","Mosquito de Brejo","Cogumelo Esporifero","Arqueiro de Junco","Caranguejo de Raiz"],"miniboss":"Oraculo Micelial","boss":"Matriarca dos Esporos","loot":["Nucleo Micelial","Manto do Brejo"],"routes":[4,5],"route_text":{"Nucleo Micelial":"O núcleo revela uma corrente de ar que leva ao Desfiladeiro dos Ventos.","Manto do Brejo":"O manto permite atravessar os canais que escondem as Ruinas da Mare."}},
	3: {"name":"Minas da Ferrugem","theme":"Túneis industriais abandonados, máquinas antigas e veios de minério vivo.","common":["Morcego de Mina","Mineiro Oco","Escaravelho de Ferro","Arqueiro Sucateiro","Golem de Rebite"],"miniboss":"Perfurador Enferrujado","boss":"Colosso de Sucata","loot":["Nucleo de Engrenagem","Martelo de Minerio"],"routes":[5,6],"route_text":{"Nucleo de Engrenagem":"O mecanismo reabre uma doca nas Ruinas da Mare.","Martelo de Minerio":"O impacto quebra o portão da Cidadela das Cinzas."}},
	4: {"name":"Desfiladeiro dos Ventos","theme":"Pontes suspensas e penhascos onde o vento esconde trilhas no céu.","common":["Corvo de Pedra","Cabra do Penhasco","Arqueiro Eolico","Besouro Planador","Limo de Nuvem"],"miniboss":"Monge da Rajada","boss":"Serpe do Vendaval","loot":["Pluma Tempestuosa","Lanca do Ceu"],"routes":[7,8],"route_text":{"Pluma Tempestuosa":"A pluma guia a jornada até a Tundra do Eco.","Lanca do Ceu":"A lança rompe o caminho para o Jardim do Crepusculo."}},
	5: {"name":"Ruinas da Mare","theme":"Templos costeiros submersos parcialmente, com marés que revelam salas secretas.","common":["Caranguejo de Coral","Enguia de Poça","Saqueador Afogado","Arqueiro de Concha","Medusa Branda"],"miniboss":"Cavaleiro da Maré Baixa","boss":"Vigia das Profundezas","loot":["Perola Abissal","Tridente Partido"],"routes":[8,9],"route_text":{"Perola Abissal":"A pérola ilumina a entrada do Jardim do Crepusculo.","Tridente Partido":"O tridente ativa o elevador para o Abismo de Cristal."}},
	6: {"name":"Cidadela das Cinzas","theme":"Uma fortaleza queimada, ainda patrulhada por armaduras sem donos.","common":["Cinza Errante","Cão de Brasa","Escudeiro Carbonizado","Arqueiro de Carvão","Gárgula Fumegante"],"miniboss":"Capitão das Brasas","boss":"Cavaleiro da Fornalha","loot":["Nucleo Incandescente","Escudo de Cinzas"],"routes":[9,10],"route_text":{"Nucleo Incandescente":"O núcleo aquece o portal do Abismo de Cristal.","Escudo de Cinzas":"O escudo protege a passagem direta para a Fortaleza do Eclipse."}},
	7: {"name":"Tundra do Eco","theme":"Campos congelados onde sons antigos retornam como ecos e ilusões.","common":["Lebre de Gelo","Lobo de Geada","Arqueiro Glacial","Golem de Neve","Mariposa Fria"],"miniboss":"Bisao do Permafrost","boss":"Tita do Gelo Silencioso","loot":["Coração Glacial","Lamina Invernal"],"routes":[10],"route_text":{"Coração Glacial":"O coração abre o acesso à Fortaleza do Eclipse."}},
	8: {"name":"Jardim do Crepusculo","theme":"Um jardim monumental que muda de forma conforme a luz e guarda memórias vivas.","common":["Broto Saltador","Mariposa Violeta","Espinho Errante","Arqueiro de Hera","Cervo de Trepadeira"],"miniboss":"Jardineiro Sem Rosto","boss":"Rainha do Jardim Velado","loot":["Semente do Crepusculo","Chicote de Espinhos"],"routes":[10],"route_text":{"Semente do Crepusculo":"A semente floresce e revela a entrada da Fortaleza do Eclipse."}},
	9: {"name":"Abismo de Cristal","theme":"Cavernas prismáticas que refratam luz, som e lembranças dos heróis.","common":["Estilhaço Vivo","Morcego Prismático","Aranha de Quartzo","Arqueiro de Luz","Sentinela Transparente"],"miniboss":"Quimera de Quartzo","boss":"Coracao Prismatico","loot":["Prisma Vivo","Fragmento Ressonante"],"routes":[10],"route_text":{"Prisma Vivo":"O prisma revela a rota para a Fortaleza do Eclipse."}},
	10: {"name":"Fortaleza do Eclipse","theme":"Uma fortaleza entre luz e sombra, construída para manter o Vazio adormecido.","common":["Vigia Umbral","Cavaleiro Sem Sombra","Corvo Eclipse","Arqueiro Crepuscular","Construto do Eclipse"],"miniboss":"Duelista do Ocaso","boss":"Regente do Eclipse","loot":["Selo do Eclipse","Manto Umbral"],"routes":[11],"route_text":{"Selo do Eclipse":"O selo destranca o Trono do Vazio.","Manto Umbral":"O manto atravessa a última barreira até o Trono do Vazio."}},
	11: {"name":"Trono do Vazio","theme":"O centro esquecido do mundo, onde as memórias roubadas foram reunidas.","common":["Fragmento Errante","Sentinela do Nada","Eco Corrompido","Arqueiro Nulo","Guardiao Desfeito"],"miniboss":"Arauto do Vazio","boss":"Soberano do Vazio","loot":["Coroa do Vazio","Fragmento do Vazio"],"routes":[]}
}

# Cada classe recebe uma revelacao curta por regiao. A escolha da rota altera
# a proxima cena; a conclusao individual depende das escolhas acumuladas.
const CHARACTER_STORIES := {
	"Mago": {
		"origin":"O Mago foi aprendiz dos Cartografos da Memoria. Ele procura recuperar uma lembrança apagada: quem ensinou a magia que carrega.",
		"chapters":["A seiva reage ao seu cajado: alguém da sua ordem esteve aqui.","As vozes do brejo reconhecem a antiga saudação dos Cartógrafos.","As máquinas foram construídas para conter magia, não para produzir minério.","O vento repete uma frase que o Mago acreditava ter esquecido.","O templo guarda um símbolo idêntico ao de seu primeiro grimório.","A fornalha revela que sua ordem ajudou a selar o Eclipse.","O gelo preserva a lembrança de uma promessa feita por seu mestre.","As flores mostram duas versões contraditórias de seu passado.","Os cristais revelam que parte de sua memória foi dividida em fragmentos.","O Regente confirma que o apagamento foi uma escolha para proteger alguém.","No Trono, o Mago decide se restaura a memória ou cria uma nova verdade."],
		"ending":"O Mago encerra a busca ao escolher o que fazer com a memória recuperada."
	},
	"Tank": {
		"origin":"O Tank foi guardião de uma caravana que desapareceu durante a primeira ruptura do Vazio. Ele busca descobrir quem sobreviveu.",
		"chapters":["Marcas de escudo mostram que alguém protegeu a floresta durante a ruptura.","Pegadas pesadas no brejo pertencem a um antigo companheiro.","As minas guardam o emblema da caravana desaparecida.","No desfiladeiro, uma ponte foi reforçada com o mesmo padrão de sua armadura.","Um diário molhado registra que parte da caravana seguiu pela maré.","A cidadela revela que a ordem dos guardiões recebeu ordens para recuar.","O gelo preserva os nomes dos que ficaram para trás.","O jardim mostra lembranças de uma despedida que o Tank não recordava.","Os cristais projetam a última formação defensiva da caravana.","O Regente revela que os desaparecidos foram usados para alimentar o selo.","No Trono, o Tank honra os companheiros libertando suas lembranças."],
		"ending":"O Tank decide o que significa proteger: guardar o passado ou libertar quem ficou preso nele."
	},
	"Equilibrado": {
		"origin":"O Equilibrado cresceu entre dois povos rivais e carrega técnicas de ambos. Sua jornada procura a origem do conflito que dividiu sua família.",
		"chapters":["Dois brasões rivais aparecem unidos nas raízes.","O brejo guarda uma carta escrita por alguém dos dois povos.","As minas mostram que ambos disputavam a mesma fonte de energia.","O vento revela uma rota usada por mensageiros dos dois lados.","As ruínas provam que os povos já dividiram o mesmo templo.","A cidadela expõe o acordo que rompeu a aliança.","O eco repete os nomes dos responsáveis pela separação.","O jardim mostra que a rivalidade foi alimentada por uma mentira.","Os cristais revelam a origem comum das duas técnicas de combate.","O Regente admite que manipulou o conflito para enfraquecer os selos.","No Trono, o Equilibrado escolhe como reconstruir a aliança sem apagar as diferenças."]
	}
}

# Campanha dividida em três atos: começo, desenvolvimento e conclusão.
# Cada região tem três grupos de inimigos, um para cada área da fase.
const AREA_ENEMIES := {
	1: [["Slime Musgoso", "Goblin Batedor", "Rastejante de Musgo"], ["Lobo Cinzento", "Cogumelo Esporífero", "Vespa Zumbidora"], ["Arqueiro Espinho-Seco", "Flor Carnívora", "Guardião de Tronco"]],
	2: [["Sapo de Lodo", "Lesma Lamacenta", "Mosquito do Brejo"], ["Lagarto Lodoso", "Aranha do Pântano", "Caranguejo de Lodo"], ["Cogumelo Roxo", "Mariposa Esporífera", "Devorador de Lodo"]],
	3: [["Rato de Mina", "Autômato Quebrado", "Morcego de Minério"], ["Escaravelho de Ferro", "Aranha de Engrenagem", "Arqueiro Mecânico"], ["Broca Ambulante", "Sentinela Enferrujada", "Golem de Sucata"]],
	4: [["Cabra Rochosa", "Lagarto de Penhasco", "Aranha de Pedra"], ["Harpia Cinzenta", "Corvo das Alturas", "Morcego do Abismo"], ["Gárgula Rachada", "Planador do Vento", "Sentinela do Penhasco"]],
	5: [["Caranguejo de Coral", "Peixe-Lâmina", "Cavalo-Marinho Selvagem"], ["Guerreiro Afogado", "Enguia Abissal", "Polvo das Ruínas"], ["Água-Viva Azul", "Concha Andante", "Guardião Coralino"]],
	6: [["Diabrete de Cinzas", "Soldado Carbonizado", "Escorpião de Cinzas"], ["Cão de Magma", "Morcego de Brasa", "Golem Vulcânico"], ["Arqueiro da Fornalha", "Máscara Incandescente", "Cavaleiro Carbonizado"]],
	7: [["Lobo da Neve", "Goblin Congelado", "Aranha Cristalina"], ["Esqueleto Glacial", "Morcego de Gelo", "Urso da Tundra"], ["Arqueiro da Nevasca", "Espírito de Gelo", "Troll Congelado"]],
	8: [["Broto Espinhoso", "Semente Saltadora", "Besouro de Rosas"], ["Aranha de Espinhos", "Cipó Andante", "Mariposa Violeta"], ["Fada Crepuscular", "Flor Mordedora", "Trepadeira Colossal"]],
	9: [["Aranha Prismática", "Besouro de Cristal", "Lagarto Cristalino"], ["Morcego Prismático", "Escorpião Prismático", "Golem Fragmentado"], ["Fragmento Flutuante", "Arqueiro de Quartzo", "Sentinela de Cristal"]],
	10: [["Soldado do Eclipse", "Cão das Sombras", "Morcego Sombrio"], ["Assassino Umbral", "Cavaleiro Caído", "Corvo Eclipse"], ["Arqueiro Negro", "Espectro da Fortaleza", "Construto Umbral"]],
	11: [["Fragmento do Vazio", "Aranha do Nada", "Inseto Dimensional"], ["Tentáculo Errante", "Cavaleiro Desfeito", "Espectro Cósmico"], ["Olho Errante", "Arqueiro Nulo", "Golem do Nada"]]
}

static func get_act_name(region_id: int) -> String:
	if region_id <= 3:
		return "ATO I — O DESPERTAR"
	if region_id <= 7:
		return "ATO II — A RUPTURA"
	return "ATO III — O FIM DO VAZIO"

static func get_area_enemies(region_id: int, area_number: int) -> Array:
	var region_areas: Array = AREA_ENEMIES.get(region_id, [])
	var index := clampi(area_number - 1, 0, 2)
	if region_areas.size() > index:
		return region_areas[index].duplicate()
	return get_common_enemies(region_id)

static func get_region(region_id: int) -> Dictionary:
	return REGIONS.get(region_id, REGIONS[1]).duplicate(true)

static func get_character_story(hero_class: String, region_id: int) -> String:
	var story: Dictionary = CHARACTER_STORIES.get(hero_class, CHARACTER_STORIES["Mago"])
	var chapters: Array = story.get("chapters", [])
	var index := clampi(region_id - 1, 0, chapters.size() - 1)
	return str(chapters[index])

static func get_character_ending(hero_class: String) -> String:
	var story: Dictionary = CHARACTER_STORIES.get(hero_class, CHARACTER_STORIES["Mago"])
	return str(story.get("ending", "Sua jornada termina com uma nova escolha."))

static func get_route_text(region_id: int, reward_name: String) -> String:
	var region := get_region(region_id)
	var route_text: Dictionary = region.get("route_text", {})
	return str(route_text.get(reward_name, "A recompensa revela uma nova passagem."))

static func get_common_enemies(region_id: int) -> Array:
	return get_region(region_id).get("common", []).duplicate()

static func get_rewards(region_id: int) -> Array:
	return get_region(region_id).get("loot", []).duplicate()
