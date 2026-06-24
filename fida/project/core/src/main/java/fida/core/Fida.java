package fida.core;

import fida.common.utils.Logger;
import fida.common.utils.FileUtils;
import fida.model.Agent;

import org.quartz.*;
import org.quartz.impl.StdSchedulerFactory;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

public class Fida {

    public static final String corelogFileName = "core.txt";
    public static final String coreConfigFile  = "config.txt";

    public static void main(String[] args) {
        Logger logger = Logger.getLogger(Fida.class, corelogFileName);

        File configFile = FileUtils.resolveConfigFile(Fida.class, coreConfigFile);
        logger.info("Reading config from: " + configFile.getAbsolutePath());

        List<Agent> agents = new ArrayList<>();

        try (BufferedReader reader = new BufferedReader(new FileReader(configFile))) {
            String line;
            while ((line = reader.readLine()) != null) {
                line = line.trim();
                if (line.isEmpty() || !line.startsWith("#")) continue;

                String[] parts = line.substring(1).split("#");
                if (parts.length < 4) {
                    logger.warn("Skipping invalid line: " + line);
                    continue;
                }

                Agent agent = new Agent();
                agent.setName(parts[0]);
                agent.setAgentClassName(parts[1]);
                agent.setStatus(parts[2]);
                agent.setCron(parts[3]);
                agents.add(agent);
                logger.info("Loaded agent: " + agent.getName());
            }
        } catch (IOException e) {
            logger.error("Failed to read " + coreConfigFile, e);
        }

        logger.info("Total agents loaded: " + agents.size());

        try {
            Scheduler scheduler = StdSchedulerFactory.getDefaultScheduler();
            scheduler.start();

            for (Agent agent : agents) {
                if (!"ON".equalsIgnoreCase(agent.getStatus())) continue;

                logger.info("Scheduling agent '" + agent.getName() + "' with cron: " + agent.getCron());

                @SuppressWarnings("unchecked")
                Class<? extends Job> jobClass =
                        (Class<? extends Job>) Class.forName(agent.getAgentClassName());

                JobDetail job = JobBuilder.newJob(jobClass)
                        .withIdentity(agent.getName())
                        .build();

                CronTrigger trigger = TriggerBuilder.newTrigger()
                        .withIdentity(agent.getName() + "-trigger")
                        .withSchedule(CronScheduleBuilder.cronSchedule(agent.getCron()))
                        .build();

                scheduler.scheduleJob(job, trigger);
            }
        } catch (Exception e) {
            logger.error("Scheduler error", e);
        }
    }

}
