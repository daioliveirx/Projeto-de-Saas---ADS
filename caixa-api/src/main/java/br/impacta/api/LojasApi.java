package br.impacta.api;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * GET /api/lojas        -> lista todas as lojas com o saldo do caixa
 * GET /api/lojas/1      -> uma loja (id 1) com o saldo do caixa
 */
@WebServlet("/api/lojas/*")
public class LojasApi extends HttpServlet {

    private static final String SQL =
        "SELECT l.idPK AS id, l.nomeFantasia, c.nome AS cidade, c.estadoSiglaFK AS estado, "
      + "       ca.valor AS saldo, ca.atualizadoEm "
      + "FROM Loja l "
      + "JOIN Cidade c ON c.idPK = l.cidadeIdFK "
      + "JOIN CaixaAtual ca ON ca.idLojaPK = l.idPK ";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            String caminho = req.getPathInfo();   // null, "/" ou "/1"
            if (caminho == null || caminho.equals("/")) {
                Resposta.json(resp, 200, Banco.consultar(SQL + "ORDER BY l.idPK"));
                return;
            }
            int id = Integer.parseInt(caminho.substring(1));
            List<Map<String, Object>> achou = Banco.consultar(SQL + "WHERE l.idPK = ?", id);
            if (achou.isEmpty()) {
                Resposta.erro(resp, 404, "Loja nao encontrada");
            } else {
                Resposta.json(resp, 200, achou.get(0));
            }
        } catch (NumberFormatException e) {
            Resposta.erro(resp, 400, "O id da loja deve ser um numero");
        } catch (Exception e) {
            Resposta.erro(resp, 500, e.getMessage());
        }
    }
}
