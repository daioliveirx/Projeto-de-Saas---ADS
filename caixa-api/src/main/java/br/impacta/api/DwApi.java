package br.impacta.api;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

/**
 * Entrega os dados do DATA MART para o time de Business Intelligence.
 *   GET /api/dw/fato-loja
 *   GET /api/dw/dim-estado
 *   GET /api/dw/dim-cidade
 *   GET /api/dw/dim-loja
 *   GET /api/dw/dim-departamento
 *   GET /api/dw/dim-historia
 */
@WebServlet("/api/dw/*")
public class DwApi extends HttpServlet {

    // so estes nomes sao aceitos (evita que alguem peca uma tabela qualquer)
    private static final Map<String, String> VIEWS = new HashMap<>();
    static {
        VIEWS.put("fato-loja", "FatoLoja");
        VIEWS.put("dim-estado", "DimEstado");
        VIEWS.put("dim-cidade", "DimCidade");
        VIEWS.put("dim-loja", "DimLoja");
        VIEWS.put("dim-departamento", "DimDepartamento");
        VIEWS.put("dim-historia", "DimHistoriaDoCaixa");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String caminho = req.getPathInfo();   // exemplo: "/fato-loja"
        if (caminho == null || caminho.length() < 2 || !VIEWS.containsKey(caminho.substring(1))) {
            Resposta.erro(resp, 404, "Use um destes: " + VIEWS.keySet());
            return;
        }
        try {
            String view = VIEWS.get(caminho.substring(1));
            Resposta.json(resp, 200, Banco.consultar("SELECT * FROM " + view));
        } catch (Exception e) {
            Resposta.erro(resp, 500, e.getMessage());
        }
    }
}
