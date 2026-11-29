package br.impacta.mini.dao;

import br.impacta.mini.model.Movimento;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/** Comandos SQL dos movimentos de caixa. */
public class MovimentoDao {

    /** Registra um movimento chamando a PROCEDURE do banco.
     *  A trigger do banco atualiza o saldo da loja sozinha. */
    public void registrar(Movimento m) throws SQLException {
        String sql = "{call registrar_movimento(?, ?, ?, ?, ?, ?)}";
        try (Connection con = Conexao.abrir();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setInt(1, m.getLojaId());
            cs.setInt(2, m.getDptoId());
            cs.setString(3, m.getNotaFiscal());
            cs.setString(4, m.getOp());
            cs.setString(5, m.getDescricao());
            cs.setDouble(6, m.getValor());
            cs.execute();
        }
    }

    /** Ultimos movimentos (mais novos primeiro). */
    public List<Movimento> listarUltimos(int limite) throws SQLException {
        String sql = "SELECT h.idPK, h.idLojaFK, l.nomeFantasia, h.idDptoFK, d.nome AS departamento, "
                   + "       h.notaFiscal, h.op, h.descricao, h.valor, h.dataHora "
                   + "FROM HistoriaMovimento h "
                   + "JOIN Loja l ON l.idPK = h.idLojaFK "
                   + "JOIN Departamento d ON d.idPK = h.idDptoFK "
                   + "ORDER BY h.dataHora DESC, h.idPK DESC LIMIT ?";
        List<Movimento> lista = new ArrayList<>();
        try (Connection con = Conexao.abrir();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limite);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Movimento m = new Movimento();
                    m.setId(rs.getInt("idPK"));
                    m.setLojaId(rs.getInt("idLojaFK"));
                    m.setLoja(rs.getString("nomeFantasia"));
                    m.setDptoId(rs.getInt("idDptoFK"));
                    m.setDepartamento(rs.getString("departamento"));
                    m.setNotaFiscal(rs.getString("notaFiscal"));
                    m.setOp(rs.getString("op"));
                    m.setDescricao(rs.getString("descricao"));
                    m.setValor(rs.getDouble("valor"));
                    m.setDataHora(rs.getString("dataHora"));
                    lista.add(m);
                }
            }
        }
        return lista;
    }
}
