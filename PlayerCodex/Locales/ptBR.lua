local _, ns = ...
if not (ns.Locale and ns.Locale.code == "ptBR") then return end

-- Portuguese (ptBR). Terms follow Blizzard's Brazilian client (docs/localization/glossary.md).
-- Plural keys: { one = 0, 1; other = 2, 3, ... }. Form of address: "você"; "%s atrás" as
-- RECENT_ALLY_INTERACTION_TIME_FORMAT; "Exibir" for Show.
ns.Locale.register("ptBR", {
  ["%d %s %d@@a date: day, short month name and year"] = "%d de %s de %d",
  ["%d %s@@a date: day and short month name"] = "%d de %s",
  ["%d days ago"] = { one = "%d dia atrás", other = "%d dias atrás" },
  ["%d duplicates will be skipped."] = {
    one = "%d duplicata será ignorada.",
    other = "%d duplicatas serão ignoradas.",
  },
  ["%d from other players will be skipped."] = {
    one = "%d nota de outro jogador será ignorada.",
    other = "%d notas de outros jogadores serão ignoradas.",
  },
  ["%d ignored players without a note will be skipped."] = {
    one = "%d jogador ignorado sem nota será deixado de fora.",
    other = "%d jogadores ignorados sem nota serão deixados de fora.",
  },
  ["%d notes"] = { one = "%d nota", other = "%d notas" },
  ["%d notes found in %s"] = { one = "%d nota encontrada no %s", other = "%d notas encontradas no %s" },
  ["%d unreadable entries will be skipped."] = {
    one = "%d entrada ilegível será ignorada.",
    other = "%d entradas ilegíveis serão ignoradas.",
  },
  ["%d weeks ago"] = { one = "%d semana atrás", other = "%d semanas atrás" },
  ["%d will be imported."] = { one = "%d nota será importada.", other = "%d notas serão importadas." },
  -- 1.3.0 (TASK-053): the conflict rule and its pages
  ["%d you rate better: you choose."] = { one = "%d que você avalia melhor: você escolhe.", other = "%d que você avalia melhor: você escolhe." },
  ["You:"] = "Você:",
  ["%s:"] = "%s:",
  ["Keep mine"] = "Manter a minha",
  ["Take theirs"] = "Usar a dele",
  ["Rating"] = "Avaliação",
  ["Skip all"] = "Pular todos",
  -- 1.3.0 (TASK-053): the sender's share line
  ["%s declined."] = "%s recusou.",
  ["No answer from %s."] = "Sem resposta de %s.",
  ["No answer from your party."] = "Sem resposta do seu grupo.",
  ["Offered to %s."] = "Oferecido a %s.",
  ["Offered to your party."] = "Oferecido ao seu grupo.",
  ["Shared with %s."] = "Compartilhado com %s.",
  ["Sharing stopped: %s is offline."] = "Compartilhamento interrompido: %s se desconectou.",
  ["Sharing with %s: %d / %d"] = "Compartilhando com %s: %d / %d",
  -- 1.3.0 (TASK-053): the toggle and the news
  ["Accept shared notes"] =
    "Aceitar notas compartilhadas",
  ["Share your notes with other players"] =
    "Compartilhe suas notas com outros jogadores",
  ["Open the list of your notes and click Share… to send the notes it shows to your party or to one player. They get an offer and decide whether to take your notes. If you rate a player worse than they do, they are asked which rating to keep."] =
    "Abra a lista das suas notas e clique em Compartilhar… para enviar as notas exibidas para o seu grupo ou para um jogador. Eles recebem uma oferta e decidem se aceitam suas notas. Se você avaliar um jogador pior do que eles, eles escolhem qual avaliação manter.",
  ["Imports ask before changing a rating"] =
    "Importações perguntam antes de mudar uma avaliação",
  ["When an import would give a player a worse rating than yours, Player Codex now asks you first, one player at a time. You decide whether to keep your rating or take the new one. If the import rates a player the same as you or better, your note stays as it is."] =
    "Quando uma importação daria a um jogador uma avaliação pior do que a sua, o Player Codex agora pergunta a você antes, um jogador por vez. Você escolhe se mantém sua avaliação ou fica com a nova. Se a importação avaliar um jogador igual a você ou melhor, sua nota continua como está.",
  -- 1.3.1 (TASK-054): the news
  ["Check notes before you import them"] =
    "Confira as notas antes de importar",
  ["When you import notes from another addon, or someone shares their notes with you, Player Codex now shows you a list first: every player, their rating and the start of their note. Look it over, then click Import to save them, or Cancel if you don't want them. Nothing is saved until you click Import."] =
    "Quando você importa notas de outro AddOn, ou alguém compartilha as notas dele com você, o Player Codex agora mostra primeiro uma lista: cada jogador, a avaliação dele e o começo da nota. Dê uma olhada e depois clique em Importar para salvá-las, ou em Cancelar se não quiser. Nada é salvo até você clicar em Importar.",
  ["No questions about players you already rated"] =
    "Sem perguntas sobre jogadores que você já avaliou",
  ["When someone leaves your party, Player Codex asks in chat if you want to rate them. It now skips players you already have a note on, so you only get asked about people who are new to you."] =
    "Quando alguém sai do seu grupo, o Player Codex pergunta no bate-papo se você quer avaliá-lo. Agora ele pula os jogadores sobre quem você já tem uma nota, então você só é perguntado sobre pessoas novas para você.",
  -- 1.3.2 (TASK-055): its news
  ["Clearer update notes"] =
    "Notas de atualização mais claras",
  ["This window now explains each change in full: what is new, where to find it and how it helps you. Below you'll find the last two updates again, explained in more detail."] =
    "Esta janela agora explica cada mudança por completo: o que há de novo, onde encontrar e como isso ajuda você. Logo abaixo, você encontra de novo as duas últimas atualizações, explicadas com mais detalhes.",
  -- 1.3.3 (TASK-056): its news
  ["One-click notes and a right-click menu"] =
    "Suas notas em um clique, e mais opções",
  ["Clicking the Player Codex button on your minimap now opens the list of all your notes. Right-click it for a small menu where you can open the settings, start the tour, see what's new or hide the button. Player Codex in the game's addon menu, at the top right of your minimap, works the same way, so you can bring the button back from there."] =
    "Clicar no botão do Player Codex no seu minimapa agora abre a lista de todas as suas notas. Clique com o botão direito para abrir uma pequena lista de opções, onde você pode abrir as configurações, iniciar o guia, ver as novidades ou ocultar o botão. O Player Codex na lista de AddOns do jogo, no canto superior direito do seu minimapa, funciona do mesmo jeito, então você pode trazer o botão de volta por lá.",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "Você saiu do seu grupo. Deseja avaliar os jogadores?",
  ["Rate the players from your party?"] =
    "Avaliar os jogadores do seu grupo?",
  ["Rate your whole party at once"] =
    "Avalie o grupo inteiro de uma vez",
  ["When you leave a party, you now get one message in chat instead of one per player. Click [Rate] in it and a window opens with everyone from that party. Pick a rating for each player and click Save. Players you rated before show their current rating, so you can change it."] =
    "Quando você sai de um grupo, agora recebe uma só mensagem no bate-papo em vez de uma por jogador. Clique em [Avaliar] nela e uma janela se abre com todos daquele grupo. Escolha uma avaliação para cada jogador e clique em Salvar. Jogadores que você já avaliou mostram a avaliação atual, para você poder mudá-la.",
  -- 1.3.0 (TASK-053): Share..., its popups and the received lists
  ["Share…"] = "Compartilhar…",
  ["Share"] = "Compartilhar",
  ["Party"] = "Grupo",
  ["A player…"] = "Um jogador…",
  ["Not in a party."] = "Você não está em um grupo.",
  ["No notes to share."] = "Nenhuma nota para compartilhar.",
  ["Only the first 500 are shared."] = "Só as 500 primeiras são compartilhadas.",
  ["All notes"] = "Todas as notas",
  ["Delete these"] = "Excluir estas",
  ["View"] = "Ver",
  ["Decline"] = "Recusar",
  ["Receiving notes from %s…"] = "Recebendo notas de %s…",
  ["%s stopped sharing."] = "%s parou de compartilhar.",
  ["Found %d notes from %s."] = { one = "%d nota encontrada de %s.", other = "%d notas encontradas de %s." },
  ["Share %d notes with which player?"] = { one = "Compartilhar %d nota com qual jogador?", other = "Compartilhar %d notas com qual jogador?" },
  ["%s shares %d notes with you."] = { one = "%s compartilha %d nota com você.", other = "%s compartilha %d notas com você." },
  ["Delete the %d notes you received from %s on %s?"] = { one = "Excluir a %1$d nota que você recebeu de %2$s em %3$s?", other = "Excluir as %1$d notas que você recebeu de %2$s em %3$s?" },
  ["Share %d notes with:"] = { one = "Compartilhar %d nota com:", other = "Compartilhar %d notas com:" },
  ["%s, %s: %d notes"] = { one = "%s, %s: %d nota", other = "%s, %s: %d notas" },
  ["%d you already have will be skipped."] = {
    one = "%d nota que você já tem será ignorada.",
    other = "%d notas que você já tem serão ignoradas.",
  },
  ["%dd ago"] = { one = "%d d atrás", other = "%d d atrás" },
  ["%dw ago"] = { one = "%d sem. atrás", other = "%d sem. atrás" },
  ["%s %s: print the addon's state for a bug report"] =
    "%s %s: exibe o estado do AddOn para um relatório de erro",
  ["%s %s: show the tour again"] = "%s %s: exibe o guia de novo",
  ["%s <name>: open your note on that character"] = "%s <nome>: abre sua nota sobre esse personagem",
  ["%s adapter off: %s is missing"] = "Adaptador do %s desativado: %s ausente",
  ["%s isn't available on this version of the game."] = "O %s não está disponível nesta versão do jogo.",
  ["%s isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "O %s não está carregado. Ative-o na lista de AddOns, digite /reload e depois importe.",
  ["%s: open your codex"] = "%s: abre seu códice",
  ["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s:",
  ["(no surname)"] = "(sem sobrenome)",
  ["(unreadable)"] = "(ilegível)",
  ["Active"] = "Ativo",
  ["Adapters: %s"] = "Adaptadores: %s",
  ["Added %s"] = "Adicionada: %s",
  ["Apr@@short month name"] = "abr.",
  ["At least one of icon or word stays on."] = "O ícone ou a palavra sempre fica visível.",
  ["Aug@@short month name"] = "ago.",
  ["Bad@@rating word"] = "Ruim",
  ["Cancel"] = "Cancelar",
  ["Chat locked (cached): %s"] = "Bate-papo bloqueado (em cache): %s",
  ["Chat ratings paused: %s. Back when it ends."] = "Avaliações do bate-papo pausadas: %s. Voltam quando terminar.",
  ["Chattynator is loaded without its hyperlink frame: no note on hover there"] =
    "O Chattynator está carregado sem o quadro de hiperlinks: lá não aparece nota ao passar o cursor",
  ["Client: %s (build %s, interface %s)"] = "Cliente: %s (compilação %s, interface %s)",
  ["Codex Note"] = "Nota do códice",
  ["Commands:"] = "Comandos:",
  ["Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you."] =
    "Copie notas e avaliações de outro AddOn de notas. Um jogador que você já tem no Player Codex mantém a sua nota, a menos que o AddOn o avalie pior: aí ele pergunta a você.",
  ["Dec@@short month name"] = "dez.",
  ["Delete"] = "Excluir",
  ["Delete note"] = "Excluir nota",
  ["Delete your note on %s?"] = "Excluir sua nota sobre %s?",
  ["Discard"] = "Descartar",
  ["Discard your unsaved changes to %s?"] = "Descartar suas alterações não salvas de %s?",
  ["Don't get fooled twice."] = "Não caia na mesma duas vezes.",
  ["Edit Codex Note"] = "Editar nota do códice",
  ["Feb@@short month name"] = "fev.",
  ["Found %d notes in %s."] = { one = "%d nota encontrada no %s.", other = "%d notas encontradas no %s." },
  ["Full name unavailable here. Player Codex needs the full first and last name."] =
    "Nome completo indisponível aqui. O Player Codex precisa do nome e do sobrenome.",
  ["Good / Neutral / Bad"] = "Bom / Neutro / Ruim",
  ["Good@@rating word"] = "Bom",
  ["Hidden names"] = "Nomes ocultos",
  ["How ratings look"] = "Aparência das avaliações",
  ["Import"] = "Importar",
  ["Import from"] = "Importar de",
  ["Import from %s"] = "Importar do %s",
  ["Import from other addons"] = "Importar de outros AddOns",
  ["Bring your notes from other addons"] =
    "Traga suas notas de outros AddOns",
  ["Imported %d notes."] = { one = "%d nota importada.", other = "%d notas importadas." },
  ["Jan@@short month name"] = "jan.",
  ["Jul@@short month name"] = "jul.",
  ["Jun@@short month name"] = "jun.",
  ["Keep editing"] = "Continuar editando",
  ["Level %d"] = "Nível %d",
  ["Mar@@short month name"] = "mar.",
  ["May@@short month name"] = "mai.",
  ["My own words"] = "Minhas próprias palavras",
  ["Mythic+ dungeon"] = "masmorra Mítica+",
  ["Negative"] = "Negativo",
  ["Neutral"] = "Neutro",
  ["Neutral@@rating word"] = "Neutro",
  ["Next"] = "Próximo",
  ["Next time they whisper you “inv”, you'll already know."] =
    "Da próxima vez que sussurrarem “inv” para você, você já vai saber.",
  ["No notes match your search."] = "Nenhuma nota corresponde à sua busca.",
  ["Not available during this match. The player's name is hidden by Blizzard until the match ends."] =
    "Indisponível durante esta partida. A Blizzard oculta o nome do jogador até o fim da partida.",
  ["Note"] = "Nota",
  ["Notes:"] = "Observações:",
  ["Nothing new to import."] = "Nada novo para importar.",
  ["Nothing new to import. All %d notes are already in your codex."] = {
    one = "Nada novo para importar. %d nota já está no seu códice.",
    other = "Nada novo para importar. Todas as %d notas já estão no seu códice.",
  },
  ["Nov@@short month name"] = "nov.",
  ["Oct@@short month name"] = "out.",
  ["Okay"] = "Ok",
  ["Options"] = "Opções",
  ["Paused during combat. Back when it ends."] = "Pausado durante o combate. Volta quando terminar.",
  ["Paused while Blizzard restricts addons."] = "Pausado enquanto a Blizzard restringe os AddOns.",
  ["Paused while Blizzard restricts addons. Back when it ends."] =
    "Pausado enquanto a Blizzard restringe os AddOns. Volta quando terminar.",
  ["Paused: %s"] = "Pausado: %s",
  ["Player Codex"] = "Player Codex",
  ["Player Codex debug"] = "Player Codex – depuração",
  ["Positive"] = "Positivo",
  ["PvP match"] = "partida JxJ",
  ["Recent errors: %s"] = "Erros recentes: %s",
  ["Restrictions: %s"] = "Restrições: %s",
  ["Right-click any player, on their portrait or their name in chat, and choose %s."] =
    "Clique com o botão direito em um jogador, no retrato ou no nome dele no bate-papo, e selecione %s.",
  ["Save"] = "Salvar",
  ["Saved notes come from another client (%s); kept as they are"] =
    "As notas salvas vêm de outro cliente (%s); mantidas como estão",
  ["Search notes"] = "Procurar notas",
  ["Secret restrictions: %s"] = "Restrições secretas: %s",
  ["Sep@@short month name"] = "set.",
  ["Show icon"] = "Exibir ícone",
  ["Show notes in player tooltips"] = "Exibir notas nas dicas de jogadores",
  ["Show notes in the Group Finder"] = "Exibir notas no Localizador de Grupos",
  ["Show ratings in chat"] = "Exibir avaliações no bate-papo",
  ["Show ratings in player lists"] = "Exibir avaliações nas listas de jogadores",
  ["Show the minimap button"] = "Exibir o botão do minimapa",
  ["Click: all notes"] = "Clique: todas as notas",
  ["Right-click: menu"] = "Clique direito: opções",
  ["Drag: move"] = "Arrastar: mover",
  -- 1.3.3 (TASK-056): the minimap button's menu
  ["What's new"] = "Novidades",
  ["Hide the minimap button"] = "Ocultar o botão do minimapa",
  -- 1.4.0 (TASK-057): add a note by typing a name
  ["Open it"] = "Abrir",
  ["Save anyway"] = "Salvar mesmo assim",
  ["Check again"] = "Verificar de novo",
  ["You already have a note on %s. Open it? What you wrote here is discarded."] =
    "Você já tem uma nota sobre %s. Abri-la? O que você escreveu aqui será descartado.",
  ["%s is not online right now, or the name is misspelled. Save the note anyway?"] =
    "%s não está on-line agora, ou o nome está escrito errado. Salvar a nota mesmo assim?",
  ["Player Codex couldn't check %s right now. Save the note anyway?"] =
    "O Player Codex não conseguiu verificar %s agora. Salvar a nota mesmo assim?",
  ["Check"] = "Verificar",
  ["Type the character's full name."] = "Digite o nome completo do personagem.",
  ["Your own realm when you leave it out."] = "Sem o reino, vale o seu.",
  ["Checking…"] = "Verificando…",
  ["Not online right now, or the name is misspelled."] = "Não está on-line agora, ou o nome está escrito errado.",
  ["No answer from the server. Try again in a moment."] = "Sem resposta do servidor. Tente de novo em um instante.",
  ["Use the full name, for example Thrall Doomhammer."] = "Use o nome completo, por exemplo Thrall Doomhammer.",
  ["That is not a character name."] = "Isso não é um nome de personagem.",
  ["Checking paused: %s. The name is saved as you typed it."] =
    "Verificação pausada: %s. O nome é salvo como você digitou.",
  ["Checking paused while Blizzard restricts addons. The name is saved as you typed it."] =
    "Verificação pausada enquanto a Blizzard restringe os AddOns. O nome é salvo como você digitou.",
  ["Add note…"] = "Nova nota…",
  ["Add a note by typing a name"] = "Adicione uma nota digitando um nome",
  ["Click Add note… in your list of notes and type a character's name. Player Codex checks the name with /who and fills in their class, race, level and guild. If they are not online, you can still save the note."] =
    "Clique em Nova nota… na sua lista de notas e digite o nome de um personagem. O Player Codex verifica o nome com /who e preenche a classe, a raça, o nível e a guilda. Se a pessoa não estiver on-line, você ainda pode salvar a nota.",
  -- 1.1.0 (TASK-047): the practice tour and the minimap button
  ["Write a note"] = "Escreva uma nota",
  ["Right-click any player and choose Codex Note. It works on names in chat, on portraits and in player lists. Try it here: click Codex Note."] =
    "Clique com o botão direito em qualquer jogador e escolha Nota do códice. Funciona nos nomes do bate-papo, nos retratos e nas listas de jogadores. Experimente aqui: clique em Nota do códice.",
  ["Rate them"] = "Avalie",
  ["Pick how you rate this player: positive, neutral or negative."] =
    "Escolha como você avalia este jogador: positivo, neutro ou negativo.",
  ["Add your note"] = "Adicione sua nota",
  ["Write what you want to remember about them."] = "Escreva o que você quer lembrar sobre ele.",
  ["Save it"] = "Salve",
  ["Click Save to keep the note. This one is practice, so nothing is kept."] =
    "Clique em Salvar para guardar a nota. Isto é só um treino, então nada é guardado.",
  ["See it later"] = "Reconheça depois",
  ["Your rating shows next to their name in chat, in tooltips, in the Group Finder and in player lists. Hover the name to read your note. In PvP matches, ratings pause until the match ends."] =
    "Sua avaliação aparece ao lado do nome no bate-papo, nas dicas, no Localizador de Grupos e nas listas de jogadores. Passe o cursor sobre o nome para ler sua nota. Em partidas JxJ, as avaliações pausam até o fim da partida.",
  ["Minimap button"] = "Botão do minimapa",
  ["A minimap button"] =
    "Um botão no minimapa",
  ["Click it to see all your notes. Right-click it for a menu with the settings, the tour and what's new. Drag it to move it."] =
    "Clique para ver todas as suas notas. Clique com o botão direito para ver as opções: configurações, guia e novidades. Arraste para movê-lo.",
  ["All your notes"] = "Todas as suas notas",
  ["Every note in one place. Search by name and filter by rating. Type /charactercodex to open it any time."] =
    "Todas as notas em um só lugar. Busque por nome e filtre por avaliação. Digite /charactercodex para abri-las a qualquer momento.",
  ["Settings"] = "Configurações",
  ["Choose how ratings look, show or hide the minimap button, and import notes from other addons. Find this page under Options > AddOns > Player Codex."] =
    "Escolha como as avaliações aparecem, mostre ou oculte o botão do minimapa e importe notas de outros addons. Esta página fica em Opções > AddOns > Player Codex.",
  ["Close your note window to continue."] = "Feche sua janela de nota para continuar.",
  ["Step %d of %d"] = "Passo %d de %d",
  ["Back"] = "Voltar",
  ["Done"] = "Concluir",
  ["Not now"] = "Agora não",
  ["Whisper"] = "Sussurrar",
  ["Invite"] = "Convidar",
  ["A clearer, step-by-step tour"] =
    "Um guia mais claro, passo a passo",
  ["The tour now walks you through Player Codex one step at a time, with Back and Next buttons. It opens each window for you, so you can see everything without another player around. Start it with Show the tour below, or from the settings."] =
    "O guia agora mostra o Player Codex um passo de cada vez, com os botões Voltar e Próximo. Ele abre cada janela para você, então dá para ver tudo sem outro jogador por perto. Inicie com Exibir o guia aqui embaixo, ou pelas configurações.",
  ["A Player Codex button now sits on the edge of your minimap. Click it to see all your notes, or right-click it for a menu with the settings and more. You can drag it around the minimap, or hide it in the settings."] =
    "Agora há um botão do Player Codex na borda do seu minimapa. Clique nele para ver todas as suas notas, ou clique com o botão direito para as configurações e outras opções. Você pode arrastá-lo ao redor do minimapa ou ocultá-lo nas configurações.",
  ["Save is now on the right"] =
    "Salvar agora fica à direita",
  ["In the note window, Save is now the button on the far right, with Cancel to its left. Cancel closes the window without saving anything."] =
    "Na janela de nota, Salvar agora é o botão na extrema direita, com Cancelar à esquerda dele. Cancelar fecha a janela sem salvar nada.",
  ["Player Codex in the addon menu"] =
    "Player Codex na lista de AddOns",
  ["Player Codex now also appears in the game's addon menu, behind the small button with a number at the top right of your minimap. If an addon of yours gathers minimap buttons into one bar, the Player Codex button now joins that bar too."] =
    "O Player Codex agora também aparece na lista de AddOns do jogo, atrás do pequeno botão com um número no canto superior direito do seu minimapa. Se um dos seus AddOns junta os botões do minimapa em uma barra, o botão do Player Codex agora também entra nela.",
  ["No more lost notes"] =
    "Chega de notas perdidas",
  ["If you close a note with changes you haven't saved, Player Codex now asks first. Choose Discard to close without saving, or Keep editing to go back to your note. A click on Cancel by mistake no longer loses what you wrote."] =
    "Se você fechar uma nota com alterações que não salvou, o Player Codex agora pergunta antes. Escolha Descartar para fechar sem salvar, ou Continuar editando para voltar à sua nota. Um clique sem querer em Cancelar não faz mais você perder o que escreveu.",
  -- 1.2.0 (TASK-051): its news
  ["Rate the players you grouped with"] =
    "Avalie os jogadores do seu grupo",
  ["When someone leaves your party after you've played together for 5 minutes, or you remove them, Player Codex asks in chat if you want to rate them. Click [Rate] in that message to give them a rating. Nothing pops up on its own, and you can turn this off in the settings."] =
    "Quando alguém sai do seu grupo depois de vocês jogarem juntos por 5 minutos, ou você o expulsa, o Player Codex pergunta no bate-papo se você quer avaliá-lo. Clique em [Avaliar] nessa mensagem para dar uma avaliação. Nada abre sozinho, e você pode desativar isso nas configurações.",
  -- 1.2.1 (TASK-052): its news
  ["Rating made simpler"] =
    "Avaliar ficou mais simples",
  ["Clicking [Rate] for one player now opens the note window, where you pick a rating and can write a note. When several players left, a window lists all of them: pick a rating for each, then click Save."] =
    "Clicar em [Avaliar] para um só jogador agora abre a janela de nota, onde você escolhe uma avaliação e pode escrever uma nota. Quando vários jogadores saíram, uma janela lista todos eles: escolha uma avaliação para cada um e depois clique em Salvar.",
  -- 1.2.0 (TASK-051): the rate line in chat
  ["%s left your party. Do you want to rate them?"] =
    "%s saiu do seu grupo. Deseja avaliar este personagem?",
  ["Rate"] = "Avaliar",
  -- the rate card
  ["Rate the players who left your group?"] =
    "Avaliar os jogadores que saíram do seu grupo?",
  -- the rate line's setting
  ["Ask to rate players who leave your group"] = "Sugerir avaliar jogadores que saem do seu grupo",
  ["Show the tour"] = "Exibir o guia",
  ["Show word"] = "Exibir palavra",
  ["Skipped %d."] = { one = "%d ignorada.", other = "%d ignoradas." },
  ["Standing"] = "Avaliação",
  ["Start tour"] = "Iniciar o guia",
  ["Status"] = "Status",
  ["Stayed after the dungeon to help finish my quest."] =
    "Ficou depois da masmorra para me ajudar a terminar minha missão.",
  ["To import from other addons, they need to be active in the game during the import."] =
    "Para importar de outros AddOns, eles precisam estar ativos no jogo durante a importação.",
  ["Took the caster ring as a rogue. Never group again."] =
    "Pegou o anel de lançador de feitiços jogando de ladino. Nunca mais em grupo.",
  ["Turn on Show word to choose the words."] = "Ative “Exibir palavra” para escolher as palavras.",
  ["Turn on a status filter to see notes."] = "Ative um filtro de status para ver notas.",
  ["Use the full name, for example /charactercodex Thrall Doomhammer."] =
    "Use o nome completo, por exemplo /charactercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "O que você quer lembrar sobre este jogador?",
  ["%s %s: show what's new"] = "%s %s: exibe as novidades",
  ["A short tour of Player Codex"] =
    "Um guia rápido do Player Codex",
  ["Your ratings in the Group Finder"] =
    "Suas avaliações no Localizador de Grupos",
  ["Ratings pause during PvP"] =
    "Avaliações pausam no JxJ",
  ["In PvP matches, and whenever Blizzard restricts addons, ratings in chat and in player lists pause. They come back as soon as it ends. Your notes are never lost, and Codex Note keeps working the whole time."] =
    "Em partidas JxJ, e sempre que a Blizzard restringe os AddOns, as avaliações no bate-papo e nas listas de jogadores ficam pausadas. Elas voltam assim que isso termina. Suas notas nunca se perdem, e Nota do códice continua funcionando o tempo todo.",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["Used iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes before? You can copy their notes into Player Codex. Go to Options > AddOns > Player Codex and pick the addon under Import from."] =
    "Usava iWillRemember, Global Ignore List, Blacklist Warden ou Personal Player Notes? Você pode copiar as notas deles para o Player Codex. Vá em Opções > AddOns > Player Codex e escolha o AddOn em Importar de.",
  ["Paused in battlegrounds and arenas. Back when you leave."] =
    "Pausado em campos de batalha e na arena. Volta quando você sair.",
  ["New to Player Codex, or want a refresher? The tour shows you around in a few steps. Start it any time by typing /charactercodex tour, or with Show the tour in the Player Codex settings."] =
    "Novo no Player Codex ou quer relembrar? O guia mostra tudo em poucos passos. Inicie quando quiser digitando /charactercodex tour, ou com Exibir o guia nas configurações do Player Codex.",
  ["Your ratings in player lists"] =
    "Suas avaliações nas listas de jogadores",
  ["Your ratings now also show in the /who list, in Recent Allies and in your guild's member list. Hover a name in any of them to read your note about that player."] =
    "Suas avaliações agora também aparecem na lista do /who, em Aliados recentes e na lista de integrantes da sua guilda. Passe o cursor sobre um nome em qualquer uma delas para ler sua nota sobre esse jogador.",
  ["Version %s"] = "Versão %s",
  ["What's new in Player Codex"] = "Novidades do Player Codex",
  ["When you look for a group, or players sign up to yours, your rating now shows next to the names of players you have a note on. Hover a name to read your note. To write a note, right-click a group or an applicant and choose Codex Note."] =
    "Quando você procura um grupo, ou jogadores se candidatam ao seu, sua avaliação agora aparece ao lado do nome dos jogadores sobre quem você tem uma nota. Passe o cursor sobre um nome para ler sua nota. Para escrever uma nota, clique com o botão direito em um grupo ou em um candidato e selecione Nota do códice.",
  ["Your codex is empty"] = "Seu códice está vazio",
  ["and %d more"] = { one = "e mais %d", other = "e mais %d" },
  ["boss encounter"] = "luta com o chefão",
  ["chat lockdown"] = "bloqueio do bate-papo",
  ["edited %s"] = "editada: %s",
  ["edited %s@@chat hover: when the note was last changed (today, 3 days ago, 21 Nov)"] = "editada: %s",
  ["leader"] = "líder",
  ["no"] = "não",
  ["none"] = "nenhum",
  ["off"] = "inativa",
  ["on"] = "ativa",
  ["restricted area"] = "área restrita",
  ["today"] = "hoje",
  ["unknown"] = "desconhecido",
  ["yes"] = "sim",
})
