Meu Bolso

Aplicativo mobile Android de controle financeiro pessoal desenvolvido em Flutter e Dart. O objetivo do projeto é permitir o acompanhamento do saldo livre em tempo real, o controle de reservas por objetivo, a gestão de compras parceladas e a previsão de fechamento mensal.

Funcionalidades

- **Configuração inicial:** No primeiro acesso, o usuário informa o saldo atual disponível, cadastra o salário e possíveis rendas extras com dia de recebimento, e registra as saídas fixas recorrentes do mês.
- **Processamento automático por data:** Entradas fixas, saídas recorrentes, gastos pontuais e parcelas são aplicados automaticamente no saldo conforme as datas chegam, com controle de histórico mensal para evitar duplicidade.
- **Cofrinhos por objetivo:** Permite criar reservas com nome do objetivo, depositar valores descontando do saldo atual, resgatar valores ou excluir o cofrinho devolvendo o saldo guardado para a carteira.
- **Gastos pontuais e compras parceladas:** Permite lançar despesas pontuais datadas e compras parceladas, calculando o valor da parcela, exibindo o mês de término e realizando o desconto mensal até a quitação. Também permite excluir qualquer registro.
- **Balanço de fim de mês:** Calcula a previsão de fechamento do mês somando o saldo atual às entradas pendentes e subtraindo as despesas fixas, parcelas e gastos pontuais restantes.
- **Persistência local:** Todos os dados são serializados em JSON e salvos localmente no dispositivo, mantendo as informações ao fechar e reabrir o aplicativo.

Tecnologias

- Flutter (Material Design 3)
- Dart
- path_provider (armazenamento local em arquivo JSON)
