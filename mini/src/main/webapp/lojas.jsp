<% String pagina = "lojas"; %>
<%@ include file="_topo.jspf" %>
<%
    List<Loja> lojas = (List<Loja>) request.getAttribute("lojas");
    List<String[]> cidades = (List<String[]>) request.getAttribute("cidades");
    double total = 0;
    if (lojas != null) { for (Loja l : lojas) { total += l.getSaldo(); } }
%>
<h1>Lojas e caixa</h1>
<p class="apoio">Saldo atual do caixa de cada loja. Para alterar um saldo, registre um movimento.</p>

<div class="duas">
  <section class="bloco">
    <div class="rolagem">
    <table>
      <thead>
        <tr><th>Loja</th><th>Cidade</th><th class="num">Saldo (R$)</th></tr>
      </thead>
      <tbody>
      <% if (lojas != null) { for (Loja l : lojas) { %>
        <tr>
          <td><%= esc(l.getNomeFantasia()) %></td>
          <td><%= esc(l.getCidade()) %>, <%= esc(l.getEstado()) %></td>
          <td class="num<%= l.getSaldo() < 0 ? " negativo" : "" %>"><%= dinheiro(l.getSaldo()) %></td>
        </tr>
      <% } } %>
      </tbody>
      <tfoot>
        <tr><td colspan="2">Total das lojas</td><td class="num<%= total < 0 ? " negativo" : "" %>"><%= dinheiro(total) %></td></tr>
      </tfoot>
    </table>
    </div>
  </section>

  <section class="bloco">
    <h2>Nova loja</h2>
    <form method="post" action="<%= ctx %>/lojas">
      <div class="campo">
        <label for="nomeFantasia">Nome fantasia</label>
        <input type="text" id="nomeFantasia" name="nomeFantasia" maxlength="50" required>
      </div>
      <div class="campo">
        <label for="cidadeId">Cidade</label>
        <select id="cidadeId" name="cidadeId" required>
          <% if (cidades != null) { for (String[] c : cidades) { %>
            <option value="<%= c[0] %>"><%= esc(c[1]) %></option>
          <% } } %>
        </select>
      </div>
      <button class="botao" type="submit">Cadastrar loja</button>
    </form>
  </section>
</div>
</main>
</body>
</html>
