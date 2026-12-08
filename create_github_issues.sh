#!/usr/bin/env bash
# Requer GitHub CLI autenticado: gh auth login
# Uso: ./create_github_issues.sh OWNER/REPO
set -e
REPO="${1:-mnedel-ops/dungeon-fighter}"

# Labels
gh label create "epic: menu e navegação" --repo "$REPO" --color 5319e7 --force
gh label create "epic: configurações" --repo "$REPO" --color 5319e7 --force
gh label create "epic: movimento" --repo "$REPO" --color 5319e7 --force
gh label create "epic: combate do jogador" --repo "$REPO" --color 5319e7 --force
gh label create "epic: vida e dano" --repo "$REPO" --color 5319e7 --force
gh label create "epic: boss" --repo "$REPO" --color 5319e7 --force
gh label create "epic: fim de partida" --repo "$REPO" --color 5319e7 --force
gh label create "epic: interface" --repo "$REPO" --color 5319e7 --force
gh label create "prioridade: Must" --repo "$REPO" --color b60205 --force
gh label create "prioridade: Should" --repo "$REPO" --color d93f0b --force
gh label create "prioridade: Could" --repo "$REPO" --color fbca04 --force
gh label create "user story" --repo "$REPO" --color 0e8a16 --force

gh issue create --repo "$REPO" --title "US-01: iniciar uma partida a partir do menu principal para lutar contra o Boss" --label "user story,epic: menu e navegação,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero iniciar uma partida a partir do menu principal para lutar contra o Boss.

**Épico:** Menu e navegação  
**Prioridade:** Must  
**Status no código:** Implementado  

### Critérios de Aceitação

- [ ] **AC1** — O menu principal exibe os botões Versus, Settings, Credits e Exit. (Teste: `TC-01-AC1`)
- [ ] **AC2** — Ao clicar em Versus, a tela de seleção de personagem é exibida. (Teste: `TC-01-AC2`)
- [ ] **AC3** — Ao clicar com o botão esquerdo na seleção de personagem, a tela de arena é exibida. (Teste: `TC-01-AC3`)
- [ ] **AC4** — Ao clicar com o botão esquerdo na tela de arena, a partida carrega com Player e Boss visíveis. (Teste: `TC-01-AC4`)
- [ ] **AC5** — Cliques repetidos rápidos nas telas de seleção não geram erro nem carregam a partida mais de uma vez. (Teste: `TC-01-AC5`)
EOF

gh issue create --repo "$REPO" --title "US-02: ver os créditos e sair do jogo para encerrar a sessão quando quiser" --label "user story,epic: menu e navegação,prioridade: Should" --body-file - <<'EOF'
**User Story**

Como jogador, quero ver os créditos e sair do jogo para encerrar a sessão quando quiser.

**Épico:** Menu e navegação  
**Prioridade:** Should  
**Status no código:** Parcial  
**Nota:** Tela de créditos não possui script de navegação de volta (verificar se há botão voltar).  

### Critérios de Aceitação

- [ ] **AC1** — Ao clicar em Credits, a tela de créditos é exibida. (Teste: `TC-02-AC1`)
- [ ] **AC2** — A tela de créditos permite voltar ao menu principal. (Teste: `TC-02-AC2`)
- [ ] **AC3** — Ao clicar em Exit, o jogo fecha em até 2 segundos. (Teste: `TC-02-AC3`)
- [ ] **AC4** — Fechar a janela durante a partida encerra o jogo sem travar. (Teste: `TC-02-AC4`)
EOF

gh issue create --repo "$REPO" --title "US-03: navegar pelas configurações para acessar áudio, vídeo, controles e acessibilidade" --label "user story,epic: configurações,prioridade: Should" --body-file - <<'EOF'
**User Story**

Como jogador, quero navegar pelas configurações para acessar áudio, vídeo, controles e acessibilidade.

**Épico:** Configurações  
**Prioridade:** Should  
**Status no código:** Implementado  
**Nota:** Navegação implementada; telas ainda sem opções funcionais (ver US-04).  

### Critérios de Aceitação

- [ ] **AC1** — Settings exibe os botões Audio, Video, Controls, Accessibility e Back. (Teste: `TC-03-AC1`)
- [ ] **AC2** — Cada botão de categoria abre a respectiva tela. (Teste: `TC-03-AC2`)
- [ ] **AC3** — O botão Back de cada sub-tela retorna para Settings. (Teste: `TC-03-AC3`)
- [ ] **AC4** — O botão Back de Settings retorna ao menu principal. (Teste: `TC-03-AC4`)
EOF

gh issue create --repo "$REPO" --title "US-04: ajustar áudio e vídeo e consultar os controles para personalizar minha experiência" --label "user story,epic: configurações,prioridade: Could" --body-file - <<'EOF'
**User Story**

Como jogador, quero ajustar áudio e vídeo e consultar os controles para personalizar minha experiência.

**Épico:** Configurações  
**Prioridade:** Could  
**Status no código:** Não implementado  
**Nota:** Telas existem, sem lógica de configuração. A tela Controls precisa listar os controles reais.  

### Critérios de Aceitação

- [ ] **AC1** — A tela Controls lista: A/D mover, W pular, J ou E atacar, Shift ou K dash. (Teste: `TC-04-AC1`)
- [ ] **AC2** — O controle de volume altera o volume de música/efeitos de forma audível. (Teste: `TC-04-AC2`)
- [ ] **AC3** — A opção de vídeo permite alternar entre janela e tela cheia. (Teste: `TC-04-AC3`)
- [ ] **AC4** — As configurações escolhidas persistem ao reabrir o jogo. (Teste: `TC-04-AC4`)
EOF

gh issue create --repo "$REPO" --title "US-05: andar para a esquerda e para a direita para me posicionar em relação ao Boss" --label "user story,epic: movimento,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero andar para a esquerda e para a direita para me posicionar em relação ao Boss.

**Épico:** Movimento  
**Prioridade:** Must  
**Status no código:** Implementado  

### Critérios de Aceitação

- [ ] **AC1** — Ao segurar D, o personagem anda para a direita com animação de caminhada. (Teste: `TC-05-AC1`)
- [ ] **AC2** — Ao segurar A, o personagem anda para a esquerda com animação de caminhada. (Teste: `TC-05-AC2`)
- [ ] **AC3** — Ao soltar a tecla, o personagem para e toca a animação Idle. (Teste: `TC-05-AC3`)
- [ ] **AC4** — O sprite e o machado viram para o lado da direção pressionada. (Teste: `TC-05-AC4`)
- [ ] **AC5** — Com A e D pressionados juntos, o personagem permanece parado. (Teste: `TC-05-AC5`)
EOF

gh issue create --repo "$REPO" --title "US-06: poder pular para desviar dos ataques do Boss" --label "user story,epic: movimento,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero poder pular para desviar dos ataques do Boss.

**Épico:** Movimento  
**Prioridade:** Must  
**Status no código:** Parcial  
**Nota:** Colisão com teto/plataforma acima depende do mapa (verificar se existe plataforma).  

### Critérios de Aceitação

- [ ] **AC1** — Ao pressionar pulo (W) no chão, o personagem deve subir. (Teste: `TC-06-AC1`)
- [ ] **AC2** — Ao pressionar pulo (W) no ar, não deve ocorrer um segundo pulo. (Teste: `TC-06-AC2`)
- [ ] **AC3** — A animação Jump é ativada na subida e a Fall na descida. (Teste: `TC-06-AC3`)
- [ ] **AC4** — Ao colidir com uma plataforma acima, o movimento vertical deve ser interrompido. (Teste: `TC-06-AC4`)
- [ ] **AC5** — Durante o pulo o personagem mantém o controle horizontal (A/D). (Teste: `TC-06-AC5`)
- [ ] **AC6** — Ao pousar, o personagem volta ao estado Idle/Walk. (Teste: `TC-06-AC6`)
EOF

gh issue create --repo "$REPO" --title "US-07: dar um dash para escapar rapidamente de ataques do Boss" --label "user story,epic: movimento,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero dar um dash para escapar rapidamente de ataques do Boss.

**Épico:** Movimento  
**Prioridade:** Must  
**Status no código:** Implementado  
**Nota:** Sem cooldown identificado no código.  

### Critérios de Aceitação

- [ ] **AC1** — Ao pressionar Shift ou K, o personagem avança ~48 px em ~0,18 s na direção para a qual está virado. (Teste: `TC-07-AC1`)
- [ ] **AC2** — A animação Dash é tocada e o controle normal retorna ao final do dash. (Teste: `TC-07-AC2`)
- [ ] **AC3** — Dash parado usa a última direção virada. (Teste: `TC-07-AC3`)
- [ ] **AC4** — Dash no ar não sofre queda durante sua duração. (Teste: `TC-07-AC4`)
- [ ] **AC5** — O dash não atravessa paredes ou limites da arena. (Teste: `TC-07-AC5`)
- [ ] **AC6** — O dash não é executado durante um ataque em andamento. (Teste: `TC-07-AC6`)
EOF

gh issue create --repo "$REPO" --title "US-08: ser mantido dentro da arena para que a luta não saia do controle" --label "user story,epic: movimento,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero ser mantido dentro da arena para que a luta não saia do controle.

**Épico:** Movimento  
**Prioridade:** Must  
**Status no código:** Implementado  

### Critérios de Aceitação

- [ ] **AC1** — O personagem não ultrapassa o limite esquerdo da arena. (Teste: `TC-08-AC1`)
- [ ] **AC2** — O personagem não ultrapassa o limite direito da arena. (Teste: `TC-08-AC2`)
- [ ] **AC3** — O personagem sempre pousa no chão e não cai para fora do mapa. (Teste: `TC-08-AC3`)
EOF

gh issue create --repo "$REPO" --title "US-09: agachar para evitar ataques altos do Boss" --label "user story,epic: movimento,prioridade: Could" --body-file - <<'EOF'
**User Story**

Como jogador, quero agachar para evitar ataques altos do Boss.

**Épico:** Movimento  
**Prioridade:** Could  
**Status no código:** Não implementado  
**Nota:** Ação move-crouch (S) mapeada, mas sem uso em player.gd.  

### Critérios de Aceitação

- [ ] **AC1** — Ao segurar S, o personagem agacha com animação própria. (Teste: `TC-09-AC1`)
- [ ] **AC2** — Ao soltar S, o personagem levanta. (Teste: `TC-09-AC2`)
- [ ] **AC3** — Agachado, o hurtbox é reduzido (evita ataque alto). (Teste: `TC-09-AC3`)
EOF

gh issue create --repo "$REPO" --title "US-10: atacar com o machado para ferir o Boss" --label "user story,epic: combate do jogador,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero atacar com o machado para ferir o Boss.

**Épico:** Combate do jogador  
**Prioridade:** Must  
**Status no código:** Implementado  

### Critérios de Aceitação

- [ ] **AC1** — Ao pressionar J ou E, o personagem executa a animação de ataque completa. (Teste: `TC-10-AC1`)
- [ ] **AC2** — O machado ataca para o lado em que o personagem está virado. (Teste: `TC-10-AC2`)
- [ ] **AC3** — É possível atacar enquanto está no ar. (Teste: `TC-10-AC3`)
- [ ] **AC4** — Apertar o ataque repetidamente não reinicia a animação no meio nem deixa a hitbox ativa após o ataque. (Teste: `TC-10-AC4`)
- [ ] **AC5** — O machado do jogador não causa dano ao próprio jogador. (Teste: `TC-10-AC5`)
EOF

gh issue create --repo "$REPO" --title "US-11: causar dano ao Boss para derrotá-lo" --label "user story,epic: combate do jogador,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero causar dano ao Boss para derrotá-lo.

**Épico:** Combate do jogador  
**Prioridade:** Must  
**Status no código:** Implementado  

### Critérios de Aceitação

- [ ] **AC1** — Um golpe do machado que acerta o Boss reduz a vida dele em 1. (Teste: `TC-11-AC1`)
- [ ] **AC2** — O Boss pisca em vermelho e fica atordoado por ~0,3 s ao ser atingido. (Teste: `TC-11-AC2`)
- [ ] **AC3** — Atacar sem alcance não causa dano ao Boss. (Teste: `TC-11-AC3`)
- [ ] **AC4** — O dano atinge o Boss mesmo se ele estiver no meio de uma ação (beam, ataque, Devour), cancelando-a. (Teste: `TC-11-AC4`)
EOF

gh issue create --repo "$REPO" --title "US-12: sofrer dano e ser empurrado ao ser atingido para sentir o impacto dos golpes do Boss" --label "user story,epic: vida e dano,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero sofrer dano e ser empurrado ao ser atingido para sentir o impacto dos golpes do Boss.

**Épico:** Vida e dano  
**Prioridade:** Must  
**Status no código:** Implementado  

### Critérios de Aceitação

- [ ] **AC1** — Cada golpe do Boss que atinge o jogador reduz sua vida em 1. (Teste: `TC-12-AC1`)
- [ ] **AC2** — O jogador toca a animação Apanhar e é empurrado para longe do Boss. (Teste: `TC-12-AC2`)
- [ ] **AC3** — Durante o hurt (~0,46 s) os controles ficam bloqueados. (Teste: `TC-12-AC3`)
- [ ] **AC4** — Se o jogador está atacando ou em dash, ser atingido cancela a ação e desativa a hitbox do machado. (Teste: `TC-12-AC4`)
EOF

gh issue create --repo "$REPO" --title "US-13: ver minha vida e a do Boss na tela para decidir quando atacar ou recuar" --label "user story,epic: vida e dano,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero ver minha vida e a do Boss na tela para decidir quando atacar ou recuar.

**Épico:** Vida e dano  
**Prioridade:** Must  
**Status no código:** A verificar  
**Nota:** Há HUD de vida; padrão de cor de vida baixa vem de patch (HealthConfig) possivelmente não aplicado.  

### Critérios de Aceitação

- [ ] **AC1** — O indicador de vida do jogador diminui a cada dano sofrido. (Teste: `TC-13-AC1`)
- [ ] **AC2** — O indicador de vida do Boss diminui a cada dano causado. (Teste: `TC-13-AC2`)
- [ ] **AC3** — O indicador fica vazio quando a vida chega a 0. (Teste: `TC-13-AC3`)
- [ ] **AC4** — O indicador muda de cor quando a vida está em ≤ 34%. (Teste: `TC-13-AC4`)
EOF

gh issue create --repo "$REPO" --title "US-14: que minha morte seja clara e definitiva para saber que perdi a luta" --label "user story,epic: vida e dano,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero que minha morte seja clara e definitiva para saber que perdi a luta.

**Épico:** Vida e dano  
**Prioridade:** Must  
**Status no código:** Parcial  
**Nota:** Morte/fade implementados; tela de derrota sem ligação (ver US-22).  

### Critérios de Aceitação

- [ ] **AC1** — Ao chegar a 0 de vida, o jogador toca a animação de morte e some em fade (~0,8 s). (Teste: `TC-14-AC1`)
- [ ] **AC2** — O jogador morto não recebe mais dano nem responde aos controles. (Teste: `TC-14-AC2`)
- [ ] **AC3** — Quando o jogador morre, o Boss para de atacar e fica parado. (Teste: `TC-14-AC3`)
EOF

gh issue create --repo "$REPO" --title "US-15: que o Boss me persiga para que a luta seja dinâmica" --label "user story,epic: boss,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero que o Boss me persiga para que a luta seja dinâmica.

**Épico:** Boss  
**Prioridade:** Must  
**Status no código:** Implementado  

### Critérios de Aceitação

- [ ] **AC1** — Fora do alcance do beam, o Boss anda em direção ao jogador. (Teste: `TC-15-AC1`)
- [ ] **AC2** — O Boss fica sempre virado para o jogador. (Teste: `TC-15-AC2`)
- [ ] **AC3** — O Boss muda de estado conforme a distância (CHASE → ACT → MANUP). (Teste: `TC-15-AC3`)
EOF

gh issue create --repo "$REPO" --title "US-16: ver o Boss atacar à distância (SMART_BEAM) para ter de decidir entre desviar ou me aproximar" --label "user story,epic: boss,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero ver o Boss atacar à distância (SMART_BEAM) para ter de decidir entre desviar ou me aproximar.

**Épico:** Boss  
**Prioridade:** Must  
**Status no código:** Implementado  

### Critérios de Aceitação

- [ ] **AC1** — A ≤ 75 px (e sem estar 'perto'), o Boss para e escolhe entre SMART_BEAM (1,5–2 s) e descanso (0,6–1,2 s). (Teste: `TC-16-AC1`)
- [ ] **AC2** — O SMART_BEAM causa 1 de dano se atingir o jogador. (Teste: `TC-16-AC2`)
- [ ] **AC3** — O beam só causa dano enquanto ativo; após o fim, não causa mais dano. (Teste: `TC-16-AC3`)
- [ ] **AC4** — Se o jogador se aproxima ('perto'), o Boss interrompe o beam e parte para o corpo a corpo. (Teste: `TC-16-AC4`)
EOF

gh issue create --repo "$REPO" --title "US-17: que o Boss parta para o corpo a corpo quando eu chegar perto para que a proximidade tenha risco" --label "user story,epic: boss,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero que o Boss parta para o corpo a corpo quando eu chegar perto para que a proximidade tenha risco.

**Épico:** Boss  
**Prioridade:** Must  
**Status no código:** Implementado  

### Critérios de Aceitação

- [ ] **AC1** — Com o jogador a ≤ 32 px (lado) / ≤ 40 px (altura), o Boss avança até encostar antes de atacar. (Teste: `TC-17-AC1`)
- [ ] **AC2** — O ataque corpo a corpo dura ~0,4 s e há pausa de ~0,6 s antes do próximo. (Teste: `TC-17-AC2`)
- [ ] **AC3** — O ataque corpo a corpo causa 1 de dano. (Teste: `TC-17-AC3`)
- [ ] **AC4** — Se o jogador se afasta (> 48 px / 60 px), o Boss cancela e volta a perseguir ou usar beam. (Teste: `TC-17-AC4`)
EOF

gh issue create --repo "$REPO" --title "US-18: poder escapar do golpe fatal do Boss (INTELLECT_EAT) para ter chance de sobreviver ficando perto demais" --label "user story,epic: boss,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero poder escapar do golpe fatal do Boss (INTELLECT_EAT) para ter chance de sobreviver ficando perto demais.

**Épico:** Boss  
**Prioridade:** Must  
**Status no código:** Implementado  

### Critérios de Aceitação

- [ ] **AC1** — Após ~3 s perto do Boss, ele inicia a telegrafia do INTELLECT_EAT (~1 s). (Teste: `TC-18-AC1`)
- [ ] **AC2** — Se o jogador se afastar durante a telegrafia, o golpe não o atinge. (Teste: `TC-18-AC2`)
- [ ] **AC3** — Se o jogador permanecer perto no fim da telegrafia, ele morre instantaneamente. (Teste: `TC-18-AC3`)
- [ ] **AC4** — Levar dano do jogador ao Boss durante a telegrafia cancela o INTELLECT_EAT. (Teste: `TC-18-AC4`)
EOF

gh issue create --repo "$REPO" --title "US-19: ver o Boss fugir ao ficar com pouca vida para sentir que estou vencendo a luta" --label "user story,epic: boss,prioridade: Should" --body-file - <<'EOF'
**User Story**

Como jogador, quero ver o Boss fugir ao ficar com pouca vida para sentir que estou vencendo a luta.

**Épico:** Boss  
**Prioridade:** Should  
**Status no código:** Implementado  
**Nota:** Há TODO no código para Boss encurralado.  

### Critérios de Aceitação

- [ ] **AC1** — Com vida ≤ 34%, o Boss entra em estado FLEE e se afasta do jogador. (Teste: `TC-19-AC1`)
- [ ] **AC2** — No estado FLEE, o Boss não ataca. (Teste: `TC-19-AC2`)
- [ ] **AC3** — O Boss para de fugir ao atingir ≥ 160 px do jogador. (Teste: `TC-19-AC3`)
- [ ] **AC4** — O Boss não atravessa paredes ao fugir. (Teste: `TC-19-AC4`)
EOF

gh issue create --repo "$REPO" --title "US-20: ver o Boss morrer de forma clara para ter a recompensa de derrotá-lo" --label "user story,epic: boss,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero ver o Boss morrer de forma clara para ter a recompensa de derrotá-lo.

**Épico:** Boss  
**Prioridade:** Must  
**Status no código:** Implementado  

### Critérios de Aceitação

- [ ] **AC1** — Ao chegar a 0 de vida, o Boss toca a animação de morte e some em fade (~1 s). (Teste: `TC-20-AC1`)
- [ ] **AC2** — O Boss morto não causa dano (hitboxes desativadas) nem recebe novo dano. (Teste: `TC-20-AC2`)
- [ ] **AC3** — Após o fade, o Boss é removido da cena. (Teste: `TC-20-AC3`)
EOF

gh issue create --repo "$REPO" --title "US-21: ver uma tela de vitória ao derrotar o Boss para poder jogar novamente" --label "user story,epic: fim de partida,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero ver uma tela de vitória ao derrotar o Boss para poder jogar novamente.

**Épico:** Fim de partida  
**Prioridade:** Must  
**Status no código:** Não implementado  
**Nota:** Telas existem, mas sinal 'died' do Boss não está ligado e botões não têm script.  

### Critérios de Aceitação

- [ ] **AC1** — Ao morrer o Boss, a tela de vitória (Glory!) é exibida. (Teste: `TC-21-AC1`)
- [ ] **AC2** — 'Fight again!' inicia nova partida com vida cheia para jogador e Boss. (Teste: `TC-21-AC2`)
- [ ] **AC3** — 'Pick new henchman!' retorna à seleção de personagem. (Teste: `TC-21-AC3`)
EOF

gh issue create --repo "$REPO" --title "US-22: ver uma tela de derrota ao morrer para poder tentar novamente" --label "user story,epic: fim de partida,prioridade: Must" --body-file - <<'EOF'
**User Story**

Como jogador, quero ver uma tela de derrota ao morrer para poder tentar novamente.

**Épico:** Fim de partida  
**Prioridade:** Must  
**Status no código:** Não implementado  
**Nota:** Telas existem, mas sinal 'died' do Player não está ligado e botões não têm script.  

### Critérios de Aceitação

- [ ] **AC1** — Ao morrer o jogador, a tela de derrota (Shame!) é exibida. (Teste: `TC-22-AC1`)
- [ ] **AC2** — 'Fight again!' inicia nova partida com vida cheia para jogador e Boss. (Teste: `TC-22-AC2`)
- [ ] **AC3** — 'Pick new henchman!' retorna à seleção de personagem. (Teste: `TC-22-AC3`)
- [ ] **AC4** — Se Boss e jogador chegam a 0 quase juntos, só uma tela de fim é exibida. (Teste: `TC-22-AC4`)
EOF

gh issue create --repo "$REPO" --title "US-23: que a imagem se adapte à minha janela para jogar em qualquer tela" --label "user story,epic: interface,prioridade: Could" --body-file - <<'EOF'
**User Story**

Como jogador, quero que a imagem se adapte à minha janela para jogar em qualquer tela.

**Épico:** Interface  
**Prioridade:** Could  
**Status no código:** Implementado  
**Nota:** Viewport 160x90, escala inteira, janela padrão 960x540.  

### Critérios de Aceitação

- [ ] **AC1** — O jogo abre em janela 960x540 em proporção 16:9. (Teste: `TC-23-AC1`)
- [ ] **AC2** — Ao redimensionar/maximizar, a imagem escala em múltiplos inteiros sem distorção. (Teste: `TC-23-AC2`)
- [ ] **AC3** — A partida mantém FPS estável por 5 minutos de jogo contínuo. (Teste: `TC-23-AC3`)
EOF
