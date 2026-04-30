#!/usr/bin/env python3
"""
配置管理器 - 统一配置加载和缓存
"""
import os
import time
import yaml
from typing import Any, Dict, Optional
import logging


class ConfigManager:
    """配置管理器 - 单例模式，支持配置热更新"""

    _instance: Optional['ConfigManager'] = None
    _config: Optional[Dict] = None
    _last_modified: float = 0
    _cache_duration: float = 1.0  # 配置缓存时间（秒）

    def __new__(cls):
        if cls._instance is None:
            cls._instance = super().__new__(cls)
        return cls._instance

    def __init__(self):
        self._config_path = "config.yaml"
        self._watchers: list = []

    def _should_reload(self) -> bool:
        """检查是否需要重新加载配置"""
        if self._config is None:
            return True

        if not os.path.exists(self._config_path):
            return False

        try:
            current_mtime = os.path.getmtime(self._config_path)
            return current_mtime > self._last_modified
        except OSError:
            return False

    def _load_config(self) -> Dict:
        """从文件加载配置"""
        if not os.path.exists(self._config_path):
            logging.warning(f"配置文件不存在: {os.path.abspath(self._config_path)}")
            return {}

        try:
            with open(self._config_path, 'r', encoding='utf-8') as f:
                self._config = yaml.safe_load(f) or {}
                self._last_modified = os.path.getmtime(self._config_path)
                logging.info(f"✓ 配置文件已加载: {os.path.abspath(self._config_path)}")

                # 通知观察者
                for watcher in self._watchers:
                    try:
                        watcher(self._config)
                    except Exception as e:
                        logging.error(f"配置观察者执行失败: {e}")

                return self._config
        except yaml.YAMLError as e:
            logging.error(f"配置文件解析失败: {e}")
            return self._config or {}
        except Exception as e:
            logging.error(f"加载配置文件失败: {e}")
            return self._config or {}

    def get_config(self) -> Dict:
        """获取完整配置（带缓存）"""
        current_time = time.time()

        if self._config is None or current_time - self._last_modified > self._cache_duration:
            if self._should_reload():
                self._load_config()

        return self._config or {}

    def get(self, *keys: str, default: Any = None) -> Any:
        """
        安全获取嵌套配置值
        用法: config.get("app", "port", default=8080)
        """
        config = self.get_config()
        result = config

        for key in keys:
            if isinstance(result, dict):
                result = result.get(key)
                if result is None:
                    return default
            else:
                return default

        return result if result is not None else default

    def get_section(self, section: str) -> Dict:
        """获取配置节"""
        return self.get_config().get(section, {})

    def reload(self) -> Dict:
        """强制重新加载配置"""
        self._last_modified = 0
        return self._load_config()

    def add_watcher(self, watcher: callable):
        """添加配置变更观察者"""
        if watcher not in self._watchers:
            self._watchers.append(watcher)

    def remove_watcher(self, watcher: callable):
        """移除配置变更观察者"""
        if watcher in self._watchers:
            self._watchers.remove(watcher)


# 创建全局配置管理器实例
config_manager = ConfigManager()


# 兼容旧接口
def load_config() -> Dict:
    """兼容旧接口"""
    return config_manager.get_config()


def get_config(*keys, default=None) -> Any:
    """兼容旧接口
    
    用法:
        get_config() -> 完整配置
        get_config("app") -> app 节
        get_config("app", "port") -> app.port
        get_config("app", "port", default=8080) -> app.port，默认 8080
    """
    if len(keys) == 0:
        return config_manager.get_config()
    elif len(keys) == 1:
        return config_manager.get_section(keys[0])
    elif len(keys) >= 2:
        return config_manager.get(*keys, default=default)


def get_api_urls(room_id: int) -> list:
    """获取B站API URL列表"""
    urls = config_manager.get("bilibili", "api_urls", default=[])
    return [url.format(room_id=room_id) for url in urls]


def get_bilibili_headers(room_id: int) -> Dict:
    """获取B站请求头"""
    headers = config_manager.get("bilibili", "headers", default={})
    return {
        k: v.format(room_id=room_id) if '{room_id}' in v else v
        for k, v in headers.items()
    }
