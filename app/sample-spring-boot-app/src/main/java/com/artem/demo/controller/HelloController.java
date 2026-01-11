package com.artem.demo.controller;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.beans.factory.annotation.Autowired;
import com.artem.demo.kafka.KafkaProducerService;

@RestController
@RequestMapping("/api")
public class HelloController {

    @Value("${spring.datasource.url:jdbc:mysql://localhost:3306/demo}")
    private String dbUrl;

    @Value("${kafka.bootstrap.servers:localhost:9092}")
    private String kafkaBootstrap;

    @GetMapping("/hello")
    public ResponseEntity<String> hello() {
        String body = String.format("Hello from Artem Demo! DB:%s KAFKA:%s", dbUrl, kafkaBootstrap);
        return ResponseEntity.ok(body);
    }

    @Autowired(required = false)
    private KafkaProducerService kafkaProducerService;

    @PostMapping("/publish")
    public ResponseEntity<String> publish(@RequestParam String message) {
        if (kafkaProducerService == null) {
            return ResponseEntity.status(503).body("Kafka not configured in this environment");
        }
        kafkaProducerService.send("messages", message);
        return ResponseEntity.ok("published");
    }
}
