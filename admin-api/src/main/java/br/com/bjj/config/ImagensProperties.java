package br.com.bjj.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "imagens")
public record ImagensProperties(String basePath, String urlPrefix) {}