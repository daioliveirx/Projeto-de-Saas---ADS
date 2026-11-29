package br.impacta.mini.model;

/** Um movimento do caixa: Receita (R) ou Despesa (D). */
public class Movimento {
    private int id;
    private int lojaId;
    private String loja;
    private int dptoId;
    private String departamento;
    private String notaFiscal;
    private String op;          // "R" ou "D"
    private String descricao;
    private double valor;
    private String dataHora;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getLojaId() { return lojaId; }
    public void setLojaId(int lojaId) { this.lojaId = lojaId; }
    public String getLoja() { return loja; }
    public void setLoja(String loja) { this.loja = loja; }
    public int getDptoId() { return dptoId; }
    public void setDptoId(int dptoId) { this.dptoId = dptoId; }
    public String getDepartamento() { return departamento; }
    public void setDepartamento(String departamento) { this.departamento = departamento; }
    public String getNotaFiscal() { return notaFiscal; }
    public void setNotaFiscal(String notaFiscal) { this.notaFiscal = notaFiscal; }
    public String getOp() { return op; }
    public void setOp(String op) { this.op = op; }
    public String getDescricao() { return descricao; }
    public void setDescricao(String descricao) { this.descricao = descricao; }
    public double getValor() { return valor; }
    public void setValor(double valor) { this.valor = valor; }
    public String getDataHora() { return dataHora; }
    public void setDataHora(String dataHora) { this.dataHora = dataHora; }
}
