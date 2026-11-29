<%@ include file="_topo.jspf" %>
<h1>Caixa da Loja - modulo de ERP</h1>
<p>Sistema simples para cadastrar lojas e registrar Receitas e Despesas.
   O saldo do caixa de cada loja e atualizado automaticamente pelo banco de dados.</p>
<ul>
  <li><a href="<%= request.getContextPath() %>/lojas">Ver lojas e saldo do caixa</a></li>
  <li><a href="<%= request.getContextPath() %>/movimentos">Registrar Receita ou Despesa</a></li>
</ul>

<h2>Demonstracao de sessao</h2>
<%
    // Exemplo de GERENCIAMENTO DE SESSAO: conta quantas vezes esta pagina foi aberta
    Integer visitas = (Integer) session.getAttribute("visitas");
    if (visitas == null) visitas = 0;
    visitas = visitas + 1;
    session.setAttribute("visitas", visitas);
%>
<p>Identificador da sua sessao: <code><%= session.getId() %></code></p>
<p>Voce abriu esta pagina <b><%= visitas %></b> vez(es) nesta sessao.</p>
</body>
</html>
