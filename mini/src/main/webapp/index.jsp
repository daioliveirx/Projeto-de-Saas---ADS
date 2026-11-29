<% String pagina = "inicio"; %>
<%@ include file="_topo.jspf" %>
<h1>Caixa da Loja</h1>
<p class="apoio">Acompanhe o saldo do caixa de cada loja e registre receitas e despesas.
   O saldo é atualizado automaticamente pelo banco de dados a cada movimento.</p>

<div class="atalhos">
  <a class="atalho" href="<%= ctx %>/lojas">
    <strong>Lojas e caixa</strong>
    <span>Veja o saldo de cada loja e cadastre novas lojas.</span>
  </a>
  <a class="atalho" href="<%= ctx %>/movimentos">
    <strong>Registrar movimento</strong>
    <span>Lance uma receita ou uma despesa no caixa de uma loja.</span>
  </a>
  <a class="atalho" href="/painel/">
    <strong>Painel de receita</strong>
    <span>Novo painel, alimentado pela API do data mart.</span>
  </a>
</div>

<section class="sessao">
  <h2>Demonstração de sessão</h2>
<%
    // Exemplo de GERENCIAMENTO DE SESSÃO: conta quantas vezes esta página foi aberta
    Integer visitas = (Integer) session.getAttribute("visitas");
    if (visitas == null) visitas = 0;
    visitas = visitas + 1;
    session.setAttribute("visitas", visitas);
%>
  <p>Identificador da sua sessão: <code><%= session.getId() %></code></p>
  <p>Você abriu esta página <strong><%= visitas %></strong> vez(es) nesta sessão.</p>
</section>
</main>
</body>
</html>
