# Referência de design roguelite — Guerreiro da Espada Azul

## Objetivo

Usar *Skul: The Hero Slayer* como referência de estrutura e ritmo, sem copiar código, arte, personagens, nomes, mapas ou conteúdo protegido. O jogo mantém identidade própria, as três classes definidas e as 11 regiões da campanha.

## Princípios observados

1. **Combate legível em meio a grupos grandes:** efeitos visuais claros, telemetria de vida e avisos de perigo.
2. **Construção de personagem por tentativa:** escolhas de recompensas alteram os atributos e incentivam combinações diferentes.
3. **Sinergias de conjunto:** itens de uma mesma família concedem bônus adicionais ao atingir quantidades específicas.
4. **Economia da tentativa:** recursos encontrados durante a jornada podem ser guardados para momentos de descanso e compra.
5. **Progressão entre tentativas:** uma moeda persistente libera melhorias pequenas e graduais.
6. **Escolha de caminhos:** a recompensa e a rota escolhida mudam a próxima região.
7. **Chefes como marcos:** minibosses e chefes devem ter identidade, padrões próprios e leitura visual.
8. **Rejogabilidade:** encontros, recompensas e rotas devem variar sem eliminar a identidade de cada região.

## Implementado nesta etapa

- Sistema de 22 relíquias originais ligadas às recompensas das 11 regiões.
- Inventário de até 6 relíquias por tentativa.
- Três famílias de relíquias: Vitalidade, Proteção e Mobilidade.
- Bônus de conjunto ao reunir 2 e 4 relíquias da mesma família.
- Bônus aplicados aos atributos do personagem sem alterar os atributos-base das três classes.
- Ouro da tentativa obtido aleatoriamente após derrotar inimigos.
- HUD para ouro e relíquias carregadas.
- Opção de descanso após derrotar o chefe regional: gastar 15 de ouro para recuperar até 40 pontos de vida.
- Fragmentos de Memória persistentes, concedidos ao concluir uma região pela primeira vez.
- Três melhorias permanentes: Vitalidade, Proteção e Mobilidade; cada nível custa 2 Fragmentos de Memória e cada melhoria tem limite de 5 níveis.
- Salvamento das relíquias, ouro, fragmentos e melhorias permanentes.

## Regras de balanceamento preservadas

- Classes Mago, Tank e Equilibrado mantêm os atributos-base definidos no projeto.
- Inimigos comuns continuam com comportamentos básicos; habilidades especiais ficam reservadas aos minibosses e chefes.
- As hordas continuam com 12–18 inimigos na primeira área, 18–24 na segunda e 24–32 na terceira, com ondas de 8–12.
- As 11 regiões, suas rotas e suas histórias individuais continuam como base da campanha.
- O projeto continua direcionado a Godot 4.8.0 e Android 11 ou superior.

## Próximas partes necessárias antes de considerar o jogo completo

1. Criar mapas jogáveis distintos para cada região e variações de salas dentro delas.
2. Implementar uma sequência de salas com escolhas entre recompensa, evento, descanso e desafio.
3. Construir uma loja completa com preços, inventário, compra e substituição de relíquias.
4. Criar padrões próprios e fases de combate para cada miniboss e chefe, respeitando a regra de habilidades especiais apenas para eles.
5. Conectar as histórias individuais a diálogos, eventos e decisões durante a exploração.
6. Integrar os sprites, animações, cenários e efeitos finais fornecidos para o projeto.
7. Testar colisões, salvamento, equilíbrio, desempenho em hordas e exportação Android no Godot 4.8.0.

## Estado de validação

Os arquivos foram atualizados no GitHub. A validação feita nesta etapa foi estática (leitura e conferência dos arquivos e alterações). O projeto ainda precisa ser aberto e executado no Godot 4.8.0; não foi feita compilação nem teste em aparelho Android nesta etapa.
