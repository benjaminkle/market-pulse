package fida.model;

public class Agent {
    private String name;
    private String agentClassName;
    private String status;
    private String cron;

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getAgentClassName() { return agentClassName; }
    public void setAgentClassName(String agentClassName) { this.agentClassName = agentClassName; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getCron() { return cron; }
    public void setCron(String cron) { this.cron = cron; }
}
