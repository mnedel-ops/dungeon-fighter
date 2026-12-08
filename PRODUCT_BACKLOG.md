# Product Backlog — DungeonFighter

Jogo de luta 2D (Godot 4.6) — Player vs Boss. Priorização MoSCoW. *Status* reflete análise do código-fonte (repo `mnedel-ops/dungeon-fighter`).

| ID | Épico | Prioridade | Status | Título |
|---|---|---|---|---|
| US-01 | Menu e navegação | Must | Implementado | iniciar uma partida a partir do menu principal para lutar contra o Boss. |
| US-02 | Menu e navegação | Should | Parcial | ver os créditos e sair do jogo para encerrar a sessão quando quiser. |
| US-03 | Configurações | Should | Implementado | navegar pelas configurações para acessar áudio, vídeo, controles e acessibilidad |
| US-04 | Configurações | Could | Não implementado | ajustar áudio e vídeo e consultar os controles para personalizar minha experiênc |
| US-05 | Movimento | Must | Implementado | andar para a esquerda e para a direita para me posicionar em relação ao Boss. |
| US-06 | Movimento | Must | Parcial | poder pular para desviar dos ataques do Boss. |
| US-07 | Movimento | Must | Implementado | dar um dash para escapar rapidamente de ataques do Boss. |
| US-08 | Movimento | Must | Implementado | ser mantido dentro da arena para que a luta não saia do controle. |
| US-09 | Movimento | Could | Não implementado | agachar para evitar ataques altos do Boss. |
| US-10 | Combate do jogador | Must | Implementado | atacar com o machado para ferir o Boss. |
| US-11 | Combate do jogador | Must | Implementado | causar dano ao Boss para derrotá-lo. |
| US-12 | Vida e dano | Must | Implementado | sofrer dano e ser empurrado ao ser atingido para sentir o impacto dos golpes do  |
| US-13 | Vida e dano | Must | A verificar | ver minha vida e a do Boss na tela para decidir quando atacar ou recuar. |
| US-14 | Vida e dano | Must | Parcial | que minha morte seja clara e definitiva para saber que perdi a luta. |
| US-15 | Boss | Must | Implementado | que o Boss me persiga para que a luta seja dinâmica. |
| US-16 | Boss | Must | Implementado | ver o Boss atacar à distância (SMART_BEAM) para ter de decidir entre desviar ou  |
| US-17 | Boss | Must | Implementado | que o Boss parta para o corpo a corpo quando eu chegar perto para que a proximid |
| US-18 | Boss | Must | Implementado | poder escapar do golpe fatal do Boss (INTELLECT_EAT) para ter chance de sobreviv |
| US-19 | Boss | Should | Implementado | ver o Boss fugir ao ficar com pouca vida para sentir que estou vencendo a luta. |
| US-20 | Boss | Must | Implementado | ver o Boss morrer de forma clara para ter a recompensa de derrotá-lo. |
| US-21 | Fim de partida | Must | Não implementado | ver uma tela de vitória ao derrotar o Boss para poder jogar novamente. |
| US-22 | Fim de partida | Must | Não implementado | ver uma tela de derrota ao morrer para poder tentar novamente. |
| US-23 | Interface | Could | Implementado | que a imagem se adapte à minha janela para jogar em qualquer tela. |


## Épico: Menu e navegação

### US-01 — Como jogador, quero iniciar uma partida a partir do menu principal para lutar contra o Boss.

**Prioridade:** Must · **Status no código:** Implementado

**Critérios de aceitação:**

1. O menu principal exibe os botões Versus, Settings, Credits e Exit.  *(Teste: TC-01-AC1)*
2. Ao clicar em Versus, a tela de seleção de personagem é exibida.  *(Teste: TC-01-AC2)*
3. Ao clicar com o botão esquerdo na seleção de personagem, a tela de arena é exibida.  *(Teste: TC-01-AC3)*
4. Ao clicar com o botão esquerdo na tela de arena, a partida carrega com Player e Boss visíveis.  *(Teste: TC-01-AC4)*
5. Cliques repetidos rápidos nas telas de seleção não geram erro nem carregam a partida mais de uma vez.  *(Teste: TC-01-AC5)*

### US-02 — Como jogador, quero ver os créditos e sair do jogo para encerrar a sessão quando quiser.

**Prioridade:** Should · **Status no código:** Parcial  
**Nota:** Tela de créditos não possui script de navegação de volta (verificar se há botão voltar).

**Critérios de aceitação:**

1. Ao clicar em Credits, a tela de créditos é exibida.  *(Teste: TC-02-AC1)*
2. A tela de créditos permite voltar ao menu principal.  *(Teste: TC-02-AC2)*
3. Ao clicar em Exit, o jogo fecha em até 2 segundos.  *(Teste: TC-02-AC3)*
4. Fechar a janela durante a partida encerra o jogo sem travar.  *(Teste: TC-02-AC4)*


## Épico: Configurações

### US-03 — Como jogador, quero navegar pelas configurações para acessar áudio, vídeo, controles e acessibilidade.

**Prioridade:** Should · **Status no código:** Implementado  
**Nota:** Navegação implementada; telas ainda sem opções funcionais (ver US-04).

**Critérios de aceitação:**

1. Settings exibe os botões Audio, Video, Controls, Accessibility e Back.  *(Teste: TC-03-AC1)*
2. Cada botão de categoria abre a respectiva tela.  *(Teste: TC-03-AC2)*
3. O botão Back de cada sub-tela retorna para Settings.  *(Teste: TC-03-AC3)*
4. O botão Back de Settings retorna ao menu principal.  *(Teste: TC-03-AC4)*

### US-04 — Como jogador, quero ajustar áudio e vídeo e consultar os controles para personalizar minha experiência.

**Prioridade:** Could · **Status no código:** Não implementado  
**Nota:** Telas existem, sem lógica de configuração. A tela Controls precisa listar os controles reais.

**Critérios de aceitação:**

1. A tela Controls lista: A/D mover, W pular, J ou E atacar, Shift ou K dash.  *(Teste: TC-04-AC1)*
2. O controle de volume altera o volume de música/efeitos de forma audível.  *(Teste: TC-04-AC2)*
3. A opção de vídeo permite alternar entre janela e tela cheia.  *(Teste: TC-04-AC3)*
4. As configurações escolhidas persistem ao reabrir o jogo.  *(Teste: TC-04-AC4)*


## Épico: Movimento

### US-05 — Como jogador, quero andar para a esquerda e para a direita para me posicionar em relação ao Boss.

**Prioridade:** Must · **Status no código:** Implementado

**Critérios de aceitação:**

1. Ao segurar D, o personagem anda para a direita com animação de caminhada.  *(Teste: TC-05-AC1)*
2. Ao segurar A, o personagem anda para a esquerda com animação de caminhada.  *(Teste: TC-05-AC2)*
3. Ao soltar a tecla, o personagem para e toca a animação Idle.  *(Teste: TC-05-AC3)*
4. O sprite e o machado viram para o lado da direção pressionada.  *(Teste: TC-05-AC4)*
5. Com A e D pressionados juntos, o personagem permanece parado.  *(Teste: TC-05-AC5)*

### US-06 — Como jogador, quero poder pular para desviar dos ataques do Boss.

**Prioridade:** Must · **Status no código:** Parcial  
**Nota:** Colisão com teto/plataforma acima depende do mapa (verificar se existe plataforma).

**Critérios de aceitação:**

1. Ao pressionar pulo (W) no chão, o personagem deve subir.  *(Teste: TC-06-AC1)*
2. Ao pressionar pulo (W) no ar, não deve ocorrer um segundo pulo.  *(Teste: TC-06-AC2)*
3. A animação Jump é ativada na subida e a Fall na descida.  *(Teste: TC-06-AC3)*
4. Ao colidir com uma plataforma acima, o movimento vertical deve ser interrompido.  *(Teste: TC-06-AC4)*
5. Durante o pulo o personagem mantém o controle horizontal (A/D).  *(Teste: TC-06-AC5)*
6. Ao pousar, o personagem volta ao estado Idle/Walk.  *(Teste: TC-06-AC6)*

### US-07 — Como jogador, quero dar um dash para escapar rapidamente de ataques do Boss.

**Prioridade:** Must · **Status no código:** Implementado  
**Nota:** Sem cooldown identificado no código.

**Critérios de aceitação:**

1. Ao pressionar Shift ou K, o personagem avança ~48 px em ~0,18 s na direção para a qual está virado.  *(Teste: TC-07-AC1)*
2. A animação Dash é tocada e o controle normal retorna ao final do dash.  *(Teste: TC-07-AC2)*
3. Dash parado usa a última direção virada.  *(Teste: TC-07-AC3)*
4. Dash no ar não sofre queda durante sua duração.  *(Teste: TC-07-AC4)*
5. O dash não atravessa paredes ou limites da arena.  *(Teste: TC-07-AC5)*
6. O dash não é executado durante um ataque em andamento.  *(Teste: TC-07-AC6)*

### US-08 — Como jogador, quero ser mantido dentro da arena para que a luta não saia do controle.

**Prioridade:** Must · **Status no código:** Implementado

**Critérios de aceitação:**

1. O personagem não ultrapassa o limite esquerdo da arena.  *(Teste: TC-08-AC1)*
2. O personagem não ultrapassa o limite direito da arena.  *(Teste: TC-08-AC2)*
3. O personagem sempre pousa no chão e não cai para fora do mapa.  *(Teste: TC-08-AC3)*

### US-09 — Como jogador, quero agachar para evitar ataques altos do Boss.

**Prioridade:** Could · **Status no código:** Não implementado  
**Nota:** Ação move-crouch (S) mapeada, mas sem uso em player.gd.

**Critérios de aceitação:**

1. Ao segurar S, o personagem agacha com animação própria.  *(Teste: TC-09-AC1)*
2. Ao soltar S, o personagem levanta.  *(Teste: TC-09-AC2)*
3. Agachado, o hurtbox é reduzido (evita ataque alto).  *(Teste: TC-09-AC3)*


## Épico: Combate do jogador

### US-10 — Como jogador, quero atacar com o machado para ferir o Boss.

**Prioridade:** Must · **Status no código:** Implementado

**Critérios de aceitação:**

1. Ao pressionar J ou E, o personagem executa a animação de ataque completa.  *(Teste: TC-10-AC1)*
2. O machado ataca para o lado em que o personagem está virado.  *(Teste: TC-10-AC2)*
3. É possível atacar enquanto está no ar.  *(Teste: TC-10-AC3)*
4. Apertar o ataque repetidamente não reinicia a animação no meio nem deixa a hitbox ativa após o ataque.  *(Teste: TC-10-AC4)*
5. O machado do jogador não causa dano ao próprio jogador.  *(Teste: TC-10-AC5)*

### US-11 — Como jogador, quero causar dano ao Boss para derrotá-lo.

**Prioridade:** Must · **Status no código:** Implementado

**Critérios de aceitação:**

1. Um golpe do machado que acerta o Boss reduz a vida dele em 1.  *(Teste: TC-11-AC1)*
2. O Boss pisca em vermelho e fica atordoado por ~0,3 s ao ser atingido.  *(Teste: TC-11-AC2)*
3. Atacar sem alcance não causa dano ao Boss.  *(Teste: TC-11-AC3)*
4. O dano atinge o Boss mesmo se ele estiver no meio de uma ação (beam, ataque, Devour), cancelando-a.  *(Teste: TC-11-AC4)*


## Épico: Vida e dano

### US-12 — Como jogador, quero sofrer dano e ser empurrado ao ser atingido para sentir o impacto dos golpes do Boss.

**Prioridade:** Must · **Status no código:** Implementado

**Critérios de aceitação:**

1. Cada golpe do Boss que atinge o jogador reduz sua vida em 1.  *(Teste: TC-12-AC1)*
2. O jogador toca a animação Apanhar e é empurrado para longe do Boss.  *(Teste: TC-12-AC2)*
3. Durante o hurt (~0,46 s) os controles ficam bloqueados.  *(Teste: TC-12-AC3)*
4. Se o jogador está atacando ou em dash, ser atingido cancela a ação e desativa a hitbox do machado.  *(Teste: TC-12-AC4)*

### US-13 — Como jogador, quero ver minha vida e a do Boss na tela para decidir quando atacar ou recuar.

**Prioridade:** Must · **Status no código:** A verificar  
**Nota:** Há HUD de vida; padrão de cor de vida baixa vem de patch (HealthConfig) possivelmente não aplicado.

**Critérios de aceitação:**

1. O indicador de vida do jogador diminui a cada dano sofrido.  *(Teste: TC-13-AC1)*
2. O indicador de vida do Boss diminui a cada dano causado.  *(Teste: TC-13-AC2)*
3. O indicador fica vazio quando a vida chega a 0.  *(Teste: TC-13-AC3)*
4. O indicador muda de cor quando a vida está em ≤ 34%.  *(Teste: TC-13-AC4)*

### US-14 — Como jogador, quero que minha morte seja clara e definitiva para saber que perdi a luta.

**Prioridade:** Must · **Status no código:** Parcial  
**Nota:** Morte/fade implementados; tela de derrota sem ligação (ver US-22).

**Critérios de aceitação:**

1. Ao chegar a 0 de vida, o jogador toca a animação de morte e some em fade (~0,8 s).  *(Teste: TC-14-AC1)*
2. O jogador morto não recebe mais dano nem responde aos controles.  *(Teste: TC-14-AC2)*
3. Quando o jogador morre, o Boss para de atacar e fica parado.  *(Teste: TC-14-AC3)*


## Épico: Boss

### US-15 — Como jogador, quero que o Boss me persiga para que a luta seja dinâmica.

**Prioridade:** Must · **Status no código:** Implementado

**Critérios de aceitação:**

1. Fora do alcance do beam, o Boss anda em direção ao jogador.  *(Teste: TC-15-AC1)*
2. O Boss fica sempre virado para o jogador.  *(Teste: TC-15-AC2)*
3. O Boss muda de estado conforme a distância (CHASE → ACT → MANUP).  *(Teste: TC-15-AC3)*

### US-16 — Como jogador, quero ver o Boss atacar à distância (SMART_BEAM) para ter de decidir entre desviar ou me aproximar.

**Prioridade:** Must · **Status no código:** Implementado

**Critérios de aceitação:**

1. A ≤ 75 px (e sem estar 'perto'), o Boss para e escolhe entre SMART_BEAM (1,5–2 s) e descanso (0,6–1,2 s).  *(Teste: TC-16-AC1)*
2. O SMART_BEAM causa 1 de dano se atingir o jogador.  *(Teste: TC-16-AC2)*
3. O beam só causa dano enquanto ativo; após o fim, não causa mais dano.  *(Teste: TC-16-AC3)*
4. Se o jogador se aproxima ('perto'), o Boss interrompe o beam e parte para o corpo a corpo.  *(Teste: TC-16-AC4)*

### US-17 — Como jogador, quero que o Boss parta para o corpo a corpo quando eu chegar perto para que a proximidade tenha risco.

**Prioridade:** Must · **Status no código:** Implementado

**Critérios de aceitação:**

1. Com o jogador a ≤ 32 px (lado) / ≤ 40 px (altura), o Boss avança até encostar antes de atacar.  *(Teste: TC-17-AC1)*
2. O ataque corpo a corpo dura ~0,4 s e há pausa de ~0,6 s antes do próximo.  *(Teste: TC-17-AC2)*
3. O ataque corpo a corpo causa 1 de dano.  *(Teste: TC-17-AC3)*
4. Se o jogador se afasta (> 48 px / 60 px), o Boss cancela e volta a perseguir ou usar beam.  *(Teste: TC-17-AC4)*

### US-18 — Como jogador, quero poder escapar do golpe fatal do Boss (INTELLECT_EAT) para ter chance de sobreviver ficando perto demais.

**Prioridade:** Must · **Status no código:** Implementado

**Critérios de aceitação:**

1. Após ~3 s perto do Boss, ele inicia a telegrafia do INTELLECT_EAT (~1 s).  *(Teste: TC-18-AC1)*
2. Se o jogador se afastar durante a telegrafia, o golpe não o atinge.  *(Teste: TC-18-AC2)*
3. Se o jogador permanecer perto no fim da telegrafia, ele morre instantaneamente.  *(Teste: TC-18-AC3)*
4. Levar dano do jogador ao Boss durante a telegrafia cancela o INTELLECT_EAT.  *(Teste: TC-18-AC4)*

### US-19 — Como jogador, quero ver o Boss fugir ao ficar com pouca vida para sentir que estou vencendo a luta.

**Prioridade:** Should · **Status no código:** Implementado  
**Nota:** Há TODO no código para Boss encurralado.

**Critérios de aceitação:**

1. Com vida ≤ 34%, o Boss entra em estado FLEE e se afasta do jogador.  *(Teste: TC-19-AC1)*
2. No estado FLEE, o Boss não ataca.  *(Teste: TC-19-AC2)*
3. O Boss para de fugir ao atingir ≥ 160 px do jogador.  *(Teste: TC-19-AC3)*
4. O Boss não atravessa paredes ao fugir.  *(Teste: TC-19-AC4)*

### US-20 — Como jogador, quero ver o Boss morrer de forma clara para ter a recompensa de derrotá-lo.

**Prioridade:** Must · **Status no código:** Implementado

**Critérios de aceitação:**

1. Ao chegar a 0 de vida, o Boss toca a animação de morte e some em fade (~1 s).  *(Teste: TC-20-AC1)*
2. O Boss morto não causa dano (hitboxes desativadas) nem recebe novo dano.  *(Teste: TC-20-AC2)*
3. Após o fade, o Boss é removido da cena.  *(Teste: TC-20-AC3)*


## Épico: Fim de partida

### US-21 — Como jogador, quero ver uma tela de vitória ao derrotar o Boss para poder jogar novamente.

**Prioridade:** Must · **Status no código:** Não implementado  
**Nota:** Telas existem, mas sinal 'died' do Boss não está ligado e botões não têm script.

**Critérios de aceitação:**

1. Ao morrer o Boss, a tela de vitória (Glory!) é exibida.  *(Teste: TC-21-AC1)*
2. 'Fight again!' inicia nova partida com vida cheia para jogador e Boss.  *(Teste: TC-21-AC2)*
3. 'Pick new henchman!' retorna à seleção de personagem.  *(Teste: TC-21-AC3)*

### US-22 — Como jogador, quero ver uma tela de derrota ao morrer para poder tentar novamente.

**Prioridade:** Must · **Status no código:** Não implementado  
**Nota:** Telas existem, mas sinal 'died' do Player não está ligado e botões não têm script.

**Critérios de aceitação:**

1. Ao morrer o jogador, a tela de derrota (Shame!) é exibida.  *(Teste: TC-22-AC1)*
2. 'Fight again!' inicia nova partida com vida cheia para jogador e Boss.  *(Teste: TC-22-AC2)*
3. 'Pick new henchman!' retorna à seleção de personagem.  *(Teste: TC-22-AC3)*
4. Se Boss e jogador chegam a 0 quase juntos, só uma tela de fim é exibida.  *(Teste: TC-22-AC4)*


## Épico: Interface

### US-23 — Como jogador, quero que a imagem se adapte à minha janela para jogar em qualquer tela.

**Prioridade:** Could · **Status no código:** Implementado  
**Nota:** Viewport 160x90, escala inteira, janela padrão 960x540.

**Critérios de aceitação:**

1. O jogo abre em janela 960x540 em proporção 16:9.  *(Teste: TC-23-AC1)*
2. Ao redimensionar/maximizar, a imagem escala em múltiplos inteiros sem distorção.  *(Teste: TC-23-AC2)*
3. A partida mantém FPS estável por 5 minutos de jogo contínuo.  *(Teste: TC-23-AC3)*
