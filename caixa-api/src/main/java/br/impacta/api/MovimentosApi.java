package br.impacta.api;

import com.google.gson.Gson;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.util.Collections;

/**
 * GET  /api/movimentos  -> ultimos 50 movimentos
 * POST /api/movimentos  -> registra um movimento. Corpo (JSON):
 *   {"lojaId":1, "dptoId":1, "notaFiscal":"NF100", "op":"R", "descricao":"Venda", "valor":250.00}
 */
@WebServlet("/api/movimentos")
public class MovimentosApi extends HttpServlet {

    /** Formato do JSON que chega no POST (os nomes dos campos sao os mesmos do JSON). */
    static class NovoMovimento {
        int lojaId;
        int dptoId;
        String notaFiscal;
        String op;
        String descricao;
        double valor;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            String sql = "SELECT idPK AS id, idLojaFK AS lojaId, idDptoFK AS dptoId, notaFiscal, op, "
                       + "descricao, valor, dataHora FROM HistoriaMovimento "
                       + "ORDER BY dataHora DESC, idPK DESC LIMIT 50";
            Resposta.json(resp, 200, Banco.consultar(sql));
        } catch (Exception e) {
            Resposta.erro(resp, 500, e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        NovoMovimento m;
        try {
            m = new Gson().fromJson(req.getReader(), NovoMovimento.class);   // JSON -> objeto
        } catch (Exception e) {
            Resposta.erro(resp, 400, "JSON invalido");
            return;
        }
        if (m == null || m.op == null || !(m.op.equals("R") || m.op.equals("D")) || m.valor <= 0) {
            Resposta.erro(resp, 400, "Informe op = R ou D e valor maior que zero");
            return;
        }
        try (Connection con = Conexao.abrir();
             CallableStatement cs = con.prepareCall("{call registrar_movimento(?, ?, ?, ?, ?, ?)}")) {
            cs.setInt(1, m.lojaId);
            cs.setInt(2, m.dptoId);
            cs.setString(3, m.notaFiscal);
            cs.setString(4, m.op);
            cs.setString(5, m.descricao);
            cs.setDouble(6, m.valor);
            cs.execute();
            Resposta.json(resp, 201, Collections.singletonMap("mensagem", "Movimento registrado"));
        } catch (Exception e) {
            // por exemplo: loja ou departamento que nao existe
            Resposta.erro(resp, 400, e.getMessage());
        }
    }
}
