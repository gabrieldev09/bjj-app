package br.com.bjj.dtos;

public record CategoriaDTO(String id, String nome, boolean habilitado) {
    public static CategoriaDTO of(br.com.bjj.models.Categoria c) {
        return new CategoriaDTO(c.getId(), c.getNome(), c.isHabilitado());
    }
}